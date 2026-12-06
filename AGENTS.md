# AGENTS

Implement deployments through OpenTofu using the existing shared providers and primitives. When a capability is missing, implement it at the appropriate generic boundary.

Read
[docs/README.md](docs/README.md) for area pages and operator runbooks.

Keep secret values out of chat, logs, and committed files.

## Implementation

- Start from evidence by reading the code and the relevant local docs before
  editing.
- Keep platform-specific behavior behind the relevant boundary.
- Implement the real runtime path without fallback-only code, lint suppressions,
  or dummy logs.
- Keep types tight and reuse existing types that already own the data.
- Preserve unrelated user changes, and do not revert work you did not make.
- Verify with the real project gates when the change warrants it, and state what
  ran and what did not.
- Report what changed, what was verified, and what residual risk remains.

## Configuration rules

1. Reuse existing OpenTofu providers, modules, and official GitHub Actions before writing custom code.

   - **Bad** Write a shell script to call a DNS API that an existing provider already supports.

     ```sh
     curl -X POST "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records" \
       -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
       --data '{"type":"CNAME","name":"status","content":"app.example.com"}'
     ```

   - **Good** Create a DNS record with an existing OpenTofu provider.

     ```hcl
     resource "cloudflare_dns_record" "status" {
       zone_id = var.zone_id
       name    = "status.example.com"
       type    = "CNAME"
       content = "app.example.com"
       ttl     = 300
     }
     ```

2. Set important OpenTofu fields explicitly, define shared values once, and use `merge()` only for settings with distinct keys.

   - **Bad** Override `vmid` inside `merge()` and repeat a retention value in every backup job.

     ```hcl
     module "backup_shop" {
       source = "./modules/backup"
       config = merge(local.backup_defaults, { vmid = 140, retention_days = 7 })
     }

     module "backup_search" {
       source = "./modules/backup"
       config = merge(local.backup_defaults, { vmid = 141, retention_days = 7 })
     }
     ```

   - **Good** Set `vmid = module.vm.vmid` directly and reuse one retention value across backup jobs.

     ```hcl
     locals {
       retention_days = 7
     }

     module "backup" {
       source         = "./modules/backup"
       for_each       = module.vm
       vmid           = each.value.vmid
       retention_days = local.retention_days
     }
     ```

3. Check whether a provider offers fields or resources for a setting before adding a configuration file.

   - **Bad** Upload a YAML file for backup frequency and retention when provider fields already support both.

     ```hcl
     resource "pveguest_file" "backup_settings" {
       node    = "host-a"
       vmid    = 140
       kind    = "vm"
       path    = "/etc/backup/settings.yaml"
       content = "schedule: daily\nretention_days: 7\n"
     }
     ```

   - **Good** Set backup frequency and retention through provider fields so an OpenTofu plan can show changes to each setting.

     ```hcl
     resource "example_backup_job" "shop" {
       vmid           = 140
       schedule       = "daily"
       retention_days = 7
     }
     ```

4. Keep each configuration format in its own file and use OpenTofu resources to install those files when possible.

   - **Bad** Embed a full YAML document in a `.tf` file and add a shell script to install it.

     ```hcl
     locals {
       service_yaml = <<-EOT
         port: 8080
         workers: 4
       EOT
     }

     resource "terraform_data" "service" {
       provisioner "local-exec" {
         command = "./install-service.sh '${local.service_yaml}'"
       }
     }
     ```

   - **Good** Store service settings in `service.yaml.tftpl` and pass its rendered contents to a provider resource.

     ```hcl
     resource "pveguest_file" "service" {
       node    = "host-a"
       vmid    = 140
       kind    = "vm"
       path    = "/etc/shop/service.yaml"
       content = templatefile("${path.module}/service.yaml.tftpl", { port = 8080, workers = 4 })
     }
     ```

5. When a format supports comments, start each file written by hand with one plain sentence that explains what it defines, who uses it, and why it exists, without definite articles.

   - **Bad**

     ```hcl
     # Set network options.
     ```

   - **Good**

     ```hcl
     # This file defines a private network that acme.inc clusters use to connect to their databases.
     ```

6. Check providers and images for current releases and use each `agoodkind` dependency’s latest published release.

   - **Bad** Hardcode an internal tool’s commit SHA and copy a provider version from an old example without checking available releases.

     ```hcl
     terraform {
       required_providers {
         proxmox = { source = "bpg/proxmox", version = "0.66.0" }
       }
     }

     locals {
       tool_url = "https://github.com/agoodkind/tool/archive/3f2a9c1e.tar.gz"
     }
     ```

   - **Good** Download an internal tool’s latest published binary and check for a current provider release before updating.

     ```hcl
     terraform {
       required_providers {
         proxmox = { source = "bpg/proxmox", version = "0.125.1" }
       }
     }

     locals {
       tool_url = "https://github.com/agoodkind/tool/releases/latest/download/tool-linux-amd64"
     }
     ```

7. Validate Configs changes with lint, OpenTofu validation, and a plan for each affected workspace, and keep automated tests out of Configs.

   - **Bad** Add a Configs test that searches for `8192`, skip planning, and edit a lint baseline to hide a finding.

     ```hcl
     run "memory" {
       assert {
         condition     = strcontains(file("main.tf"), "8192")
         error_message = "VM memory is not 8192."
       }
     }
     ```

   - **Good** Fix lint findings in source and show an OpenTofu plan that increases VM memory from 4 GB to 8 GB.

     ```
       ~ resource "proxmox_virtual_environment_vm" "shop" {
           ~ memory {
               ~ dedicated = 4096 -> 8192
             }
         }

     Plan: 0 to add, 1 to change, 0 to destroy.
     ```

8. Handle one-time removals and state moves during a reviewed cutover and keep only current desired infrastructure in OpenTofu configuration.

   - **Bad** Replace its resource block with a permanent record of its removal.

     ```hcl
     removed {
       from = cloudflare_dns_record.old_status

       lifecycle {
         destroy = true
       }
     }
     ```

   - **Good** Delete this obsolete DNS record’s resource block and apply a plan that shows OpenTofu will remove it.

     ```diff
     -resource "cloudflare_dns_record" "old_status" {
     -  zone_id = var.zone_id
     -  name    = "old-status.example.com"
     -  type    = "CNAME"
     -  content = "status.example.com"
     -  ttl     = 300
     -}
     ```

   If a resource must stay live when OpenTofu stops managing it, use two PRs:

     1. Replace its resource block with `removed` and set `destroy = false` in PR 1, then apply and check that OpenTofu no longer tracks it and it still exists.
     2. Delete that `removed` block in PR 2 after both checks pass.

   If a resource or module needs a new OpenTofu address, use two PRs:

     1. Change the address and add a `moved` block in PR 1.
     2. After PR 1 applies successfully, verify that every affected workspace tracks the same resources at their new addresses. Open PR 2 to remove the `moved` block.

9. Each PR that changes deployment configuration must support an automatic OpenTofu apply after merge. Supply all required values through the merged configuration or the workspace’s preconfigured inputs and credentials. Give each rollout stage its own PR and verify that its apply succeeds before merging the next stage.

   - **Bad** Merge one PR and require an operator to run it twice with different `-var` arguments.

     ```sh
     tofu apply -var stage=bootstrap
     tofu apply -var stage=join
     ```

   - **Good** Merge a PR that starts the first K3s server. After its apply succeeds, merge a second PR that joins the other servers.

     ```diff
      guests:
        k3s-1: { kind: vm, vmid: 124, group: k3s }
     +  k3s-2: { kind: vm, vmid: 127, group: k3s }
     +  k3s-3: { kind: vm, vmid: 128, group: k3s }
     ```

## Workspace scope

- Give each independent application deployment its own OpenTofu root, encrypted state, and state lock, with host placement as a configuration input.

  - **Bad** Put Acme QA and production in one workspace and deploy QA with `-target`.

    ```sh
    tofu -chdir=acme apply -target=module.qa
    ```

  - **Good** In this fictional rename, Acme gives QA and production separate workspaces and keeps host placement in configuration.

    | What changes | Old name | New name |
    | --- | --- | --- |
    | Acme production workspace | `hostabc/acme-prod` | `acme/prod` |
    | Acme QA workspace | `hostxyz/acme-qa` | `acme/qa` |
    | Proxmox node | `hostabc` | `proxmox-01` |
    | Shared host workspace | `hostabc/host` | `proxmox-01` |

- Keep shared networking, storage, permissions, and guests in a host workspace, and give shared services their own workspaces.

  - **Bad** Make Shop QA create its own VM, and a network bridge and DNS zone that production also uses.

    ```hcl
    resource "proxmox_virtual_environment_vm" "shop" {
      node_name = "host-a"
      vm_id     = 140
    }
    ```

  - **Good** Create Shop QA's VM in `host-a`, and manage shared DNS records in `shared/dns`.

    ```hcl
    resource "proxmox_virtual_environment_vm" "guest" {
      for_each  = local.guests
      node_name = "host-a"
      vm_id     = each.value.vmid
    }
    ```

- Pass nonsecret inputs explicitly and limit each plan and apply to its selected workspace.

  - **Bad** Plan `host-a` along with Shop QA just to find a VM ID.

    ```sh
    tofu -chdir=host-a output -raw shop_qa_vmid
    ```

  - **Good** Read Shop QA's hosts from `hosts/host-a.yaml` and plan only `shop/qa`.

    ```yaml
    guests:
      shop-qa-1: { kind: vm, vmid: 140, group: shop-qa }
    ```

    ```hcl
    locals {
      host_a = yamldecode(file("${path.root}/../../hosts/host-a.yaml"))
      hosts  = { for name, guest in local.host_a.guests : name => guest if guest.group == "shop-qa" }
    }
    ```

- Give each managed setting one OpenTofu resource as its owner.

  - **Bad** Set memory for that same VM in both a VM resource and a separate guest configuration resource.

    ```hcl
    resource "proxmox_virtual_environment_vm" "shop" {
      memory {
        dedicated = 4096
      }
    }

    resource "pveguest_vm_options" "shop" {
      options = { memory = "8192" }
    }
    ```

  - **Good** Set Shop QA VM memory in its VM resource.

    ```hcl
    resource "proxmox_virtual_environment_vm" "shop" {
      memory {
        dedicated = 8192
      }
    }
    ```

- Keep guest creation, disks, and base setup in the host workspace, and keep services in each app environment’s workspace.

  - **Bad** Create and configure Shop QA’s VM, disks, and services in `shop/qa`.

    ```hcl
    resource "proxmox_virtual_environment_vm" "shop" {
      node_name = "host-a"
      vm_id     = 140
    }

    resource "pveguest_systemd_unit" "shop" {
      node = "host-a"
      vmid = proxmox_virtual_environment_vm.shop.vm_id
      kind = "vm"
      name = "shop.service"
    }
    ```

  - **Good** Create Shop QA’s VM and disks in `host-a`, and configure its services in `shop/qa`.

    ```hcl
    resource "pveguest_systemd_unit" "shop" {
      for_each = local.hosts
      node     = "host-a"
      vmid     = each.value.vmid
      kind     = each.value.kind
      name     = "shop.service"
    }
    ```

- When moving resources between workspaces, verify that resource IDs and planned actions match before and after transfer.

  - **Bad** Accept a workspace move even though OpenTofu plans to replace Shop QA’s existing VM.

    ```
      # proxmox_virtual_environment_vm.guest["shop-qa-1"] must be replaced

    Plan: 1 to add, 0 to change, 1 to destroy.
    ```

  - **Good** Verify that Shop QA keeps its VM ID and that plans before and after a state transfer both propose zero changes.

    ```
    No changes.
    ```

## Credential scope

**Scope a credential to what it controls. Keep deployment location separate.**

- Application credentials belong to an **app and environment**.
- Infrastructure credentials belong to a **specific cluster**.
- State credentials belong to an **OpenTofu workspace**.
- Shared tooling credentials belong to the **tool or service**.
- Addresses and connection settings belong in **configuration**.

Name application credentials by app and environment so moving an app to another host does not require renaming its credentials.
