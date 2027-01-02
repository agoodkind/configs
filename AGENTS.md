# AGENTS

Implement deployments through OpenTofu using the existing shared providers and primitives. When a capability is missing, implement it at the appropriate generic boundary.

Read operator runbooks under [docs/](docs/).

Keep secret values out of chat, logs, and committed files.

## Implementation

- Start from evidence by reading the code and the relevant local docs before
  editing.
- Keep platform-specific behavior behind the relevant boundary.
- Implement the real runtime path without fallback-only code, lint suppressions,
  or dummy logs.
- Keep types tight and reuse existing types that already own the data.
- Preserve unrelated user changes, and do not revert work you did not make.
- Treat IPv6 connectivity as P0, prefer `[::1]` and `[::]` over IPv4 literals in configuration files and bindings, and test IPv6 connectivity before IPv4.
- Verify with the real project gates when the change warrants it, and state what
  ran and what did not.
- Report what changed, what was verified, and what residual risk remains.

### Local validation

Install OpenTofu, TFLint, Go, OPA, and Regal before running these checks from the repository root. These commands validate configuration without accessing OpenBao, R2 state, or host infrastructure.

1. Check OpenTofu formatting:

   ```bash
   tofu fmt -check -recursive opentofu
   ```

2. Run TFLint across all OpenTofu directories:

   ```bash
   TFLINT_CONFIG_FILE="$PWD/.tflint.hcl" tflint --chdir=opentofu --recursive
   ```

3. Validate all runnable OpenTofu workspaces (`tofu-workflows` downloads the latest custom provider releases into a temporary local mirror, initializes each workspace without a backend, and runs `tofu validate`):

   ```bash
   go run github.com/agoodkind/tofu-workflows/cmd/tofu-workflows@main workspace validate \
     --directory opentofu \
     --provider-mirror registry.tf.infra.goodkind.io/goodkind/linux=agoodkind/terraform-provider-linux \
     --provider-mirror registry.tf.infra.goodkind.io/goodkind/pveguest=agoodkind/terraform-provider-pveguest \
     --provider-mirror registry.tf.infra.goodkind.io/goodkind/smtp2go=agoodkind/terraform-provider-smtp2go
   ```

4. When editing `policies/`, check Rego formatting, run Regal, and run OPA unit tests for each affected bundle:

   ```bash
   opa fmt --list --fail policies
   regal lint -c policies/.regal/config.yaml policies
   opa test policies/lib -v
   opa test policies/lib policies/bundles/common/guardrails -v
   opa test policies/lib policies/bundles/protected/critical_graph -v
   opa test policies/lib policies/bundles/protected/additive_credentials -v
   ```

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

4. Keep each configuration format in its own file under a `files/` subdirectory inside the owning workspace or module, and use OpenTofu resources to install those files when possible.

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

   - **Good** Store service settings in `files/service.yaml.tftpl` and pass its rendered contents to a provider resource.

     ```hcl
     resource "pveguest_file" "service" {
       node    = "host-a"
       vmid    = 140
       kind    = "vm"
       path    = "/etc/shop/service.yaml"
       content = templatefile("${path.module}/files/service.yaml.tftpl", { port = 8080, workers = 4 })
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

6. Check third-party providers and images for current stable releases, and always consume internal packages, binaries, images, and tools from their `latest` published release without pinning a release tag, commit SHA, or static checksum in Configs.

   - **Bad** Pin an internal tool to a hardcoded release tag and checksum or a commit archive, and copy an old third-party provider version without checking current releases.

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
       tool_release_tag = "202601150900-12-3f2a9c1"
       tool_sha256      = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
       tool_url         = "https://github.com/example-org/tool/releases/download/${local.tool_release_tag}/tool_linux_amd64.tar.gz"
       helper_url       = "https://github.com/example-org/helper/archive/3f2a9c1e.tar.gz"
     }
     ```

   - **Good** Fetch internal tools from `releases/latest/download` or an internal package repository without hardcoded version pins, and check for a current stable third-party provider release before updating.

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
       tool_url = "https://github.com/example-org/tool/releases/latest/download/tool_linux_amd64.tar.gz"
     }

     resource "linux_download" "tool" {
       url  = local.tool_url
       path = "/var/cache/tool/tool_linux_amd64.tar.gz"
     }
     ```

7. Validate OpenTofu changes with lint, OpenTofu validation, and a plan for each affected workspace, and keep automated OpenTofu tests out of Configs (generic Rego policy tests under `policies/` follow Rule 18).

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

9. Each PR that changes deployment configuration must support an automatic OpenTofu apply after merge. Supply all required values through the merged configuration or the workspace’s preconfigured inputs and credentials. Give each rollout stage its own PR and verify that its apply succeeds before merging the next stage. Never re-run a failed `Terrakube apply` workflow run in GitHub Actions. Always queue a new apply on the latest commit per workspace directly in Terrakube.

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

15. Isolate blast radius across shared modules so changing one host, site, or service does not trigger plans in unrelated workspaces. Split shared settings into small leaf modules, look up external resources directly in the consuming workspace, and avoid central aggregator modules or shared service lists.

    - **Bad** Re-export host inventory, site modules, and a combined secret store map from one parent module so editing one entry triggers plans across unrelated workspaces.

      `opentofu/modules/contracts/main.tf`:

      ```hcl
      locals {
        vaults = jsondecode(file("${path.module}/vaults.json"))
      }

      module "site_a" {
        source      = "../../sites/site-a"
        root_domain = local.root_domain
      }

      module "host_a" {
        source = "../../hosts/host-a"
      }
      ```

    - **Good** Import only the leaf modules that a workspace reads and look up that workspace's own secret store directly by name.

      `opentofu/shop/qa/wiring.tf`:

      ```hcl
      module "contracts" {
        source = "../../modules/contracts/global"
      }

      module "site" {
        source      = "../../sites/site-a"
        root_domain = module.contracts.root_domain
      }
      ```

      `opentofu/shop/qa/secrets.tf`:

      ```hcl
      locals {
        secret_path = "shop_qa/api-token"
      }

      ephemeral "vault_kv_secret_v2" "service" {
        mount = local.secrets_kv_mount
        name  = local.secret_path
      }
      ```

16. Use [gh-stack](https://github.com/github/gh-stack) to open linked stacked pull requests for dependent changes or a series of related changes so each pull request presents one reviewable layer. When a later pull request depends on an earlier apply, merge one pull request at a time from the bottom of the stack and verify its apply before merging the next pull request.

    - **Bad** Combine an import cutover and its cleanup, or several dependent rollout steps, into one large pull request or unrelated standalone pull requests that hide their order.

      ```sh
      git checkout -b host-a-everything
      gh pr create --title "Import storage, configure workloads, and clean up"
      ```

    - **Good** Place each dependent stage in its own branch from bottom to top and submit the series as a linked stack.

      ```sh
      gh stack init host-a-storage-import
      # commit stage 1
      gh stack add host-a-storage-cleanup
      # commit stage 2
      gh stack submit --auto
      ```

17. Whenever adding or exposing a new proxied hostname, API, webhook, health check, or OIDC endpoint behind Cloudflare, inspect `opentofu/shared/cloudflare-waf` and verify whether Cloudflare WAF rules need an update in the same pull request. Zone security runs on full security (Super Bot Fight Mode, Browser Integrity Check, and managed rules), which blocks non-browser and automated clients unless a scoped skip rule allows those paths.

    - **Bad** Publish a new proxied webhook or OIDC discovery endpoint without checking `opentofu/shared/cloudflare-waf`, leaving automated callers blocked by Super Bot Fight Mode or Browser Integrity Check.

      ```hcl
      resource "cloudflare_dns_record" "api" {
        zone_id = var.zone_id
        name    = "api.example.com"
        type    = "CNAME"
        content = var.tunnel_target
        proxied = true
      }
      ```

    - **Good** Check `opentofu/shared/cloudflare-waf` for the new hostname and add a scoped path skip rule when automated clients, webhooks, or service-to-service OIDC requests target that hostname.

      ```hcl
      locals {
        service_api_expression = "(http.host eq \"api.example.com\" and starts_with(http.request.uri.path, \"/v1/\"))"
      }
      ```

18. Prefer isolating blast radius through workspace boundaries, declaring exact runtime-critical resources in `output "maintenance_critical_resources"` (in each protected workspace and each critical reusable child module), or updating `terrakube_policy_set_parameter` inputs (`protected_deletes`, `safe_updates`, `maintenance_guidance`, `guidance`) before adding new Rego rules. Keep resource `depends_on` strictly for OpenTofu creation ordering; `protected/critical_graph` resolves only explicit workspace and child-module `maintenance_critical_resources` contracts and fails closed when a declared child module omits that output. Write Rego under `policies/` only for reusable plan-time governance across workspaces, and never duplicate OpenTofu formatting, TFLint, validation, or provider schema checks.

    - Use `import rego.v1` and start every `.rego` file with a one-sentence header comment (Rule 5) plus short plain-English comments explaining each section and rule.
    - Place shared plan and dependency-graph helpers under `policies/lib/plan` (`package lib.plan`), and place each Terrakube bundle at `policies/bundles/<tier>/<name>/terraform/analysis/rules.rego` (`package terraform.analysis`).
    - Export `deny` (for `hard_mandatory` bundles) or `soft_mandatory` (for `soft_mandatory` bundles) as a set of violation objects containing `rule_id`, `resource`, and `message`, and annotate the entry rule with `# METADATA` and `# entrypoint: true`.
    - Fail closed when required plan data or declarations are missing, and read concrete provider types, safe-update attributes, protected values, and runbook links from `data.terrakube.inputs` via `terrakube_policy_set_parameter` in `opentofu/terrakube/workspaces/policies.tf`.
    - Keep every `.rego` file and `*_test.rego` fixture provider-agnostic and free of real hostnames, site names, workspace names, VM IDs, bucket names, or repository URLs; write tests only with fictional generic resources such as `example_vm` or `example_policy`.
    - When adding a new bundle directory, add it to the `policy-test` matrix in `.github/workflows/ci.yml` and wire its `terrakube_policy_set` in `opentofu/terrakube/workspaces/policies.tf`.
    - Run `opa fmt --list --fail policies`, `regal lint -c policies/.regal/config.yaml policies`, and `opa test` locally before committing.

    - **Bad** Hardcode a real host, bucket, or provider resource inside a Rego bundle or `*_test.rego` fixture.

      ```rego
      test_prod_host_pauses if {
        plan := {"resource_changes": [{"address": "proxmox_virtual_environment_vm.host_a_129"}]}
      }
      ```

    - **Good** Read provider rules from `data.terrakube.inputs` and test pure policy behavior with fictional `example_*` resources.

      ```rego
      test_critical_node_pauses if {
        plan := {"resource_changes": [{"address": "module.compute[\"node-1\"].example_vm.node"}]}
      }
      ```

19. Pull request previews (`plan-only`) report `soft_mandatory` policy warnings without requiring approval in Terrakube, and post-merge apply submission automatically rejects stale `plan-only` `waitingApproval` jobs. When a post-merge Terrakube apply pauses in `waitingApproval` under an OPA policy, never override the pause, weaken `output "maintenance_critical_resources"`, or add a `terrakube_policy_exemption` without the operator's explicit authorization. Inspect the flagged resource, dependency root, and maintenance class, read [docs/maintenance.md](docs/maintenance.md), verify that every command and target in the matching procedure is accurate for the current change and live cluster state, and work with the operator to execute those verified steps before approving the run.

    - **Bad** Click Approve on a paused `soft_mandatory` apply or add a policy exemption automatically so a deployment finishes without operator coordination.

    - **Good** Report the paused resource and maintenance class, verify the drain, approval, health-check, and resume steps from [docs/maintenance.md](docs/maintenance.md) against current state, and coordinate with the operator to complete maintenance safely.

## Workspace scope

- Align each runnable workspace with one independent deployment and failure boundary, backed by its own remote state and lock. Keep non-runnable shared modules separate from runnable workspaces, and do not combine environments in one state or deploy routine changes with `-target`.

  - **Bad** Put Acme QA and production in one workspace and deploy QA with `-target`, or place a non-runnable helper module inside `opentofu/acme/shared`.

    ```sh
    tofu -chdir=acme apply -target=module.qa
    ```

  - **Good** Give each environment its own runnable workspace and keep host placement in configuration.

    | What changes | Old name | New name |
    | --- | --- | --- |
    | Acme production workspace | `hostabc/acme-prod` | `acme/prod` |
    | Acme QA workspace | `hostxyz/acme-qa` | `acme/qa` |
    | Hypervisor node | `hostabc` | `host-a` |
    | Shared host workspace | `hostabc/host` | `host-a` |

- Name every Terrakube workspace by replacing slashes with hyphens in its relative path under `opentofu/`. Use site-first paths for physical machines (`opentofu/<site>/<model>-<index>/{host,access,bootstrap}`) and appliance-first paths for site-local platforms (`opentofu/<platform>/<role>/<site>` for multi-cluster platforms such as `kubernetes`, or `opentofu/<platform>/<site>` for single-appliance platforms such as `seaweedfs`). Keep non-runnable inventory data in `opentofu/hosts/<site>/<model>` and `opentofu/sites/<site>` separate from runnable workspaces.

  - **Bad** Put physical hosts at the root of `opentofu/` without a site or index, embed the hypervisor implementation name (`proxmox/`) in machine paths, or name a storage workspace after a hardware model (`seaweedfs/r640`).

  - **Good** Place physical machine layers at `opentofu/collingwood/r640-1/host`, `opentofu/collingwood/r640-1/access`, and `opentofu/collingwood/vp6670-1/bootstrap`, and place site-local platforms at `opentofu/kubernetes/infra/collingwood` and `opentofu/seaweedfs/collingwood`.

- Separate physical host capacity from the workloads that run on it. Manage hypervisors, host networking, storage pools, and generic compute guests in host workspaces without referencing application names or application secret stores.

  - **Bad** Create an application VM and shared network bridge inside `shop/qa`.

    ```hcl
    resource "proxmox_virtual_environment_vm" "shop" {
      node_name = "host-a"
      vm_id     = 140
    }
    ```

  - **Good** Create generic compute guests, disks, and network interfaces in the host workspace from declarative inventory.

    ```hcl
    resource "proxmox_virtual_environment_vm" "guest" {
      for_each  = local.guests
      node_name = local.host.node
      vm_id     = each.value.vmid
    }
    ```

- Co-locate declarative settings with the workspace that owns them instead of maintaining central registries across workspaces. Derive repeatable network or identity fields from one source definition, and pass nonsecret inputs explicitly through modules rather than cross-workspace state queries.

  - **Bad** Plan `host-a` along with `shop/qa` just to read a VM ID from remote state.

    ```sh
    tofu -chdir=host-a output -raw shop_qa_vmid
    ```

  - **Good** Read host inventory through `module "host"` in `wiring.tf` within the platform workspace that provisions the cluster, and plan only the selected workspace.

    `opentofu/kubernetes/shop-qa/site-a/wiring.tf`:

    ```hcl
    module "host" {
      source = "../../../hosts/host-a"
    }
    ```

- Separate platform cluster workspaces from tenant service workspaces, and keep non-production environments isolated from production. Cluster workspaces provision the container runtime, cluster-wide networking or operators, and tenant namespaces, then publish scoped tenant credentials. Tenant workspaces authenticate only to their target platform and edge APIs without hypervisor access or host imports, and manage their own public ingress, DNS records, and certificates alongside their workload.

  - **Bad** Create a VM, bootstrap a cluster, and deploy application Helm releases in one `shop/qa` workspace, or connect QA backups to production storage.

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

  - **Good** Provision VMs in the host workspace, bootstrap the cluster and namespace RBAC in `kubernetes/shop-qa/site-a`, and deploy `helm_release` charts and public endpoints in `shop/qa` without hypervisor credentials.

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

  - **Bad** Set memory for the same VM in both a VM resource and a separate guest options resource.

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

  - **Good** Set VM memory in its owning VM resource.

    ```hcl
    resource "proxmox_virtual_environment_vm" "shop" {
      memory {
        dedicated = 8192
      }
    }
    ```

- When moving resources between workspaces, verify that resource IDs remain unchanged and that plans before and after transfer propose zero unintended replacements.

  - **Bad** Accept a workspace move when OpenTofu plans to replace an existing VM.

    ```
      # proxmox_virtual_environment_vm.guest["shop-qa-1"] must be replaced

    Plan: 1 to add, 0 to change, 1 to destroy.
    ```

  - **Good** Verify that the resource keeps its ID and that plans before and after state transfer propose zero changes.

    ```
    No changes.
    ```

## Credential scope

Scope each credential to the single boundary it controls rather than the host that currently runs the workload. Moving an application or service to another host or cluster must not require renaming its credentials.

Credential boundaries:

| Scope | Controls |
| --- | --- |
| Application and environment | Runtime secrets and external APIs for one service in one environment |
| Platform cluster | Node bootstrap, cluster operators, and tenant namespace provisioning for one cluster |
| Workspace state | State storage and locking for one OpenTofu workspace |
| Physical host | Hypervisor, host networking, and generic guest provisioning on one machine |
| Shared tool | One shared automation or delivery service |

- Keep secret values out of OpenTofu state. Read secrets through `ephemeral` resources and write generated secrets through write-only attributes such as `password_wo` with explicit version counters, using non-ephemeral data sources only when a provider schema rejects ephemeral values.
- Use underscores in secret vault names and contract map keys so identifiers match across providers and HCL attribute access.
- Require interactive human approval only for trust-root bootstrap actions that provider APIs cannot automate, such as creating an initial workspace identity. After onboarding a workspace, manage all downstream keys, tokens, and workload credentials declaratively through ordered OpenTofu pull requests without manual secret copying or custom scripts.
- Keep recovery credentials independent of the services they recover. Authenticate foundational cluster or secret-broker workspaces with an out-of-band identity so operators can rebuild an offline broker without circular dependencies, while routine workspaces authenticate through scoped broker tokens.
- Confine high-privilege minting credentials to a dedicated minter workspace when an upstream provider lacks self-service scoping. Let individual services opt in through a small manifest in their own directory discovered with `fileset()`, and write a narrow key into each service's own secret store so services do not read shared administrative vaults.
