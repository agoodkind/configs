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

     `opentofu/shop/prod/wiring.tf`:

     ```hcl
     module "backup_shop" {
       source = "../../modules/backup"
       config = merge(local.backup_defaults, { vmid = 140, retention_days = 7 })
     }

     module "backup_search" {
       source = "../../modules/backup"
       config = merge(local.backup_defaults, { vmid = 141, retention_days = 7 })
     }
     ```

   - **Good** Set `vmid = each.value.vmid` directly in `wiring.tf` and define the shared retention value once in `backup.tf`.

     `opentofu/shop/prod/backup.tf`:

     ```hcl
     locals {
       retention_days = 7
     }
     ```

     `opentofu/shop/prod/wiring.tf`:

     ```hcl
     module "backup" {
       source         = "../../modules/backup"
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

     `opentofu/host-a/providers.tf`:

     ```hcl
     terraform {
       required_providers {
         proxmox = { source = "bpg/proxmox", version = "0.66.0" }
       }
     }
     ```

     `opentofu/host-a/tools.tf`:

     ```hcl
     locals {
       tool_url = "https://github.com/agoodkind/tool/archive/3f2a9c1e.tar.gz"
     }
     ```

   - **Good** Download an internal tool’s latest published binary and check for a current provider release before updating.

     `opentofu/host-a/providers.tf`:

     ```hcl
     terraform {
       required_providers {
         proxmox = { source = "bpg/proxmox", version = "0.125.1" }
       }
     }
     ```

     `opentofu/host-a/tools.tf`:

     ```hcl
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

8. Handle one-time imports, removals, and state moves during a reviewed cutover and keep only current desired infrastructure in OpenTofu configuration. Place `import` blocks only in `imports.tf`, `moved` blocks only in `moved.tf`, and `removed` blocks only in `removed.tf` inside the workspace directory, and keep those blocks out of feature `.tf` files. Delete `imports.tf`, `moved.tf`, and `removed.tf` in the immediate follow-up PR after apply verification.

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

     1. Delete its resource block from its feature `.tf` file and add a `removed` block with `destroy = false` in `removed.tf` in PR 1, then apply and verify that OpenTofu dropped it from state while the live resource still runs.
     2. Delete `removed.tf` in PR 2 after both checks pass.

   If a resource or module needs a new OpenTofu address, use two PRs:

     1. Update the address and add a `moved` block in `moved.tf` in PR 1.
     2. After PR 1 applies successfully, verify that every affected workspace tracks the same resources at their new addresses. Open PR 2 to delete `moved.tf`.

   If OpenTofu must adopt an existing live resource, use two PRs:

     1. Declare the resource in its feature `.tf` file and add an `import` block in `imports.tf` in PR 1, then apply and verify that OpenTofu imports the resource without replacing it.
     2. Delete `imports.tf` in PR 2 after apply verification passes.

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

10. Put `module` blocks, `for` comprehensions, `merge()` calls, derived expressions, and module output bindings in `wiring.tf` without literal values other than `module` `source` and `version` strings. Keep literal settings and `resource`, `data`, and `ephemeral` blocks in feature `.tf` files without `module` blocks, `for` comprehensions, or `merge()` calls.

    - **Bad** Declare `module "base"` in `guest-base.tf` and put literal constants inside `wiring.tf`.

      `opentofu/host-a/guest-base.tf`:

      ```hcl
      module "base" {
        source   = "../modules/base"
        timezone = "America/Los_Angeles"
      }
      ```

    - **Good** Define literal settings in `guests.tf` and wire `module "base"` in `wiring.tf`.

      `opentofu/host-a/guests.tf`:

      ```hcl
      locals {
        guest_timezone = "America/Los_Angeles"
      }
      ```

      `opentofu/host-a/wiring.tf`:

      ```hcl
      module "base" {
        source   = "../modules/base"
        timezone = local.guest_timezone
      }
      ```

11. Express conditional values through declarative maps and `compact()` comprehensions in `wiring.tf` instead of ternary expressions (`? :`).

    - **Bad** Branch with a ternary expression inside a module or resource argument.

      `opentofu/modules/acme/workloads/wiring.tf`:

      ```hcl
      locals {
        ca_values = length(compact([local.ca.secret])) > 0 ? { ca = local.ca } : {}
      }
      ```

    - **Good** Derive optional map entries in `wiring.tf` with a `compact()` comprehension and a key constant from `defaults.tf`.

      `opentofu/modules/acme/workloads/defaults.tf`:

      ```hcl
      locals {
        ca_values_key = "customCa"
      }
      ```

      `opentofu/modules/acme/workloads/wiring.tf`:

      ```hcl
      locals {
        ca_values = {
          for secret in compact([local.ca.secret]) :
          local.ca_values_key => { secret = secret, key = local.ca.key }
        }
      }
      ```

12. Reference map entries and single nested blocks with dot access (`.key`), `one()`, and top-level block names instead of bracket subscripts (`["key"]` or `[0]`) outside `imports.tf`, `moved.tf`, and `removed.tf`.

    - **Bad** Use `[0]` block indices or bracket map lookups in resource configuration.

      ```hcl
      resource "helm_release" "operator" {
        namespace = kubernetes_namespace_v1.app.metadata[0].name
      }

      resource "proxmox_virtual_environment_container" "guest" {
        lifecycle {
          ignore_changes = [operating_system[0].template_file_id]
        }
      }
      ```

    - **Good** Use `one()` for single nested blocks and top-level block names in `ignore_changes`.

      ```hcl
      resource "helm_release" "operator" {
        namespace = one(kubernetes_namespace_v1.app.metadata).name
      }

      resource "proxmox_virtual_environment_container" "guest" {
        lifecycle {
          ignore_changes = [operating_system]
        }
      }
      ```

13. Omit `prevent_destroy`, `validation`, `precondition`, `postcondition`, and OpenTofu test or `check` blocks.

    - **Bad** Add `prevent_destroy` or variable `validation` blocks in OpenTofu files.

      ```hcl
      resource "proxmox_virtual_environment_container" "guest" {
        lifecycle {
          prevent_destroy = true
        }
      }
      ```

    - **Good** Rely on reviewed OpenTofu plans and workspace scope without `prevent_destroy` or inline `validation` blocks.

      ```hcl
      resource "proxmox_virtual_environment_container" "guest" {
        lifecycle {
          ignore_changes = [operating_system]
        }
      }
      ```

14. Whenever adding an upstream versioned dependency such as an OpenTofu provider, Helm chart, container image, binary download, or CLI tool version, verify or add matching Renovate tracking in `.github/renovate.json` in the same pull request.

    - **Bad** Add a pinned upstream Helm chart version in `.tf` locals without a matching `.github/renovate.json` manager, leaving chart upgrades manual.

      `opentofu/modules/acme/cluster/operators.tf`:

      ```hcl
      locals {
        operator_repo = "https://charts.example.com"
        operator_ver  = "3.0.14"
      }
      ```

    - **Good** Use the local naming pattern matched by `.github/renovate.json` or add a `customManagers` regex entry in `.github/renovate.json` in the same pull request.

      `opentofu/modules/acme/cluster/operators.tf`:

      ```hcl
      locals {
        operator_chart_repository = "https://charts.example.com"
        operator_chart_name       = "example-operator"
        operator_chart_version    = "3.0.14"
      }
      ```

15. Keep host inventory, site modules, application contracts, and per-area 1Password vault IDs out of shared global contracts. Store global settings in a leaf directory (`opentofu/modules/contracts/global`), store each 1Password vault ID in its own leaf module under `opentofu/modules/contracts/vaults/<vault>`, and import only the host, site, application, and vault modules that each workspace uses.

    - **Bad** Re-export host inventory, site modules, and a combined vault ID map from a parent `opentofu/modules/contracts` module so editing one host, site, or vault triggers plans across unrelated workspaces.

      `opentofu/modules/contracts/main.tf`:

      ```hcl
      locals {
        onepassword_vaults = jsondecode(file("${path.module}/onepassword-vaults.json"))
      }

      module "site_a" {
        source      = "../../sites/site-a"
        root_domain = local.root_domain
      }

      module "host_a" {
        source = "../../hosts/host-a"
      }
      ```

    - **Good** Keep global settings in `opentofu/modules/contracts/global` and wire each workspace in `wiring.tf` only to the host, site, and vault leaf modules it reads.

      `opentofu/shop/qa/wiring.tf`:

      ```hcl
      module "contracts" {
        source = "../../modules/contracts/global"
      }

      module "host" {
        source = "../../hosts/host-a"
      }

      module "site" {
        source      = "../../sites/site-a"
        root_domain = module.contracts.root_domain
      }

      module "vault_shop_qa" {
        source = "../../modules/contracts/vaults/shop_qa"
      }
      ```

## Workspace scope

- Keep `opentofu/<app>/*` directories for runnable OpenTofu workspaces only, each with its own remote state and lock. Place non-runnable shared definitions under `opentofu/hosts/<host>`, `opentofu/sites/<site>`, `opentofu/modules/contracts`, and `opentofu/modules/<area>`.

  - **Bad** Put Acme QA and production in one workspace and deploy QA with `-target`, or place a non-runnable helper module inside `opentofu/acme/shared`.

    ```sh
    tofu -chdir=acme apply -target=module.qa
    ```

  - **Good** Give each environment its own runnable workspace and keep host placement in configuration.

    | What changes | Old name | New name |
    | --- | --- | --- |
    | Acme production workspace | `hostabc/acme-prod` | `acme/prod` |
    | Acme QA workspace | `hostxyz/acme-qa` | `acme/qa` |
    | Proxmox node | `hostabc` | `proxmox-01` |
    | Shared host workspace | `hostabc/host` | `proxmox-01` |

- Keep hardware, base networking, generic Proxmox resource pools (`/pool/kubernetes`, `/pool/storage`, `/pool/control-plane`), and generic infrastructure guests (`k3s` nodes, `terrakube`, `seaweedfs`, `clyde`) in Proxmox host workspaces (`vp6670`, `suburban/host`, `poweredge/host`) without referencing application names or writing into application vaults.

  - **Bad** Create an application VM, shared network bridge, and shared DNS zone inside `shop/qa`.

    ```hcl
    resource "proxmox_virtual_environment_vm" "shop" {
      node_name = "host-a"
      vm_id     = 140
    }
    ```

  - **Good** Create generic guests, disks, VFs, and base setup in the host workspace, and manage shared DNS records in `shared/cloudflare-dns`.

    ```hcl
    resource "proxmox_virtual_environment_vm" "guest" {
      for_each  = local.guests
      node_name = local.host.node
      vm_id     = each.value.vmid
    }
    ```

- Define one flat `guests` map in `opentofu/hosts/<host>/inventory.tf` and derive addresses, CIDRs, MAC addresses, FQDNs, routes, and mail relays in `opentofu/hosts/<host>/wiring.tf`. Define site domains and network prefixes in `opentofu/sites/<site>`, global domains and shared settings in `opentofu/modules/contracts/global`, per-vault 1Password IDs in `opentofu/modules/contracts/vaults/<vault>`, and app-scoped contracts in `opentofu/modules/contracts/<app>`. Import each host, site, vault, and app contract directly from workspaces that read it, pass nonsecret inputs explicitly, and limit each plan and apply to its selected workspace.

  - **Bad** Plan `host-a` along with `shop/qa` just to read a VM ID, or read raw YAML files with inline `for` filters inside a root workspace.

    ```sh
    tofu -chdir=host-a output -raw shop_qa_vmid
    ```

  - **Good** Read host inventory through `module "host"` in `wiring.tf` and plan only the selected workspace.

    `opentofu/shop/qa/wiring.tf`:

    ```hcl
    module "host" {
      source = "../../hosts/host-a"
    }
    ```

- Separate Kubernetes cluster workspaces (`kubernetes/<app>-<env>/<site>`) from namespace-scoped application workspaces (`<app>/<env>`). Cluster workspaces bootstrap K3s, install `StorageClass` and database operators, configure namespace RBAC, and write scoped deployer credentials to the cluster 1Password vault. Application workspaces authenticate only to the Kubernetes API without Proxmox credentials and deploy standalone OCI Helm charts through `helm_release`, using one standalone YAML template per Kubernetes manifest instead of multi-document templates or Helmfile. Keep QA storage and clusters (`seaweedfs/qa`, `kubernetes/<app>-qa/<site>`) isolated from production without cross-environment runtime links.

  - **Bad** Create a VM, install K3s, and deploy application Helm releases in one `shop/qa` workspace, or connect QA backups to production SeaweedFS.

    ```hcl
    resource "proxmox_virtual_environment_vm" "shop" {
      node_name = "host-a"
      vm_id     = 140
    }

    resource "helm_release" "shop" {
      name       = "shop"
      repository = "oci://ghcr.io/example"
      chart      = "shop"
    }
    ```

  - **Good** Create K3s VMs in the host workspace, install K3s and database operators in `kubernetes/shop-qa/site-a`, and deploy `helm_release` charts in `shop/qa` using Kubernetes API credentials only.

    `opentofu/shop/qa/application.tf`:

    ```hcl
    resource "helm_release" "shop" {
      name       = "shop"
      namespace  = local.namespace
      repository = local.chart_repository
      chart      = local.chart_name
      version    = local.chart_version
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
- Use underscores instead of hyphens or dots in active 1Password vault names and contract map keys.
- Store each secret in its own 1Password item (`Password` for single-line values, `Document` for multiline values, `SSH Key` for SSH keys), and read secrets with `ephemeral "onepassword_item"`. Use `data "onepassword_item"` only when a provider argument rejects ephemeral values.
- Scope Proxmox feature and pool tokens to `proxmox_<host>` vaults without referencing application names, and authenticate each Terrakube workspace with its own read-only `tofu-<workspace>` 1Password service account.
- Use `Touch ID` only for `1Password` administrator actions that infrastructure code cannot automate. `1Password` allows only a human administrator to create or edit `Connect` tokens and service accounts. Onboarding a new service workspace requires `Touch ID` once to create its `Connect` token and add its vault to the `shared/cloudflare-tokens` token. After onboarding, do not use `Touch ID` or custom scripts to copy tunnel tokens or narrow API keys that `OpenTofu` can manage through ordered PRs.
- Mint narrow `Cloudflare` API keys only in `opentofu/shared/cloudflare-tokens`. As a narrow exception, its `Connect` token receives write access to all service vaults so adding a tunnel to an existing service later requires only a PR without `Touch ID`. That workspace reads `account-token-minter` and saves each narrow key in the target service vault with `password_wo`. Each service workspace creates its own `Cloudflare` tunnel and installs `cloudflared` using the key in its own vault. Do not grant service workspaces access to vault `cloudflare_shared` or deploy service connectors from `shared/cloudflare-zero-trust`.

Name application credentials by app and environment so moving an app to another host does not require renaming its credentials.
