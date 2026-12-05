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

   - **Good** Create a DNS record with an existing OpenTofu provider.
   - **Bad** Write a shell script to call a DNS API that an existing provider already supports.

2. Set important OpenTofu fields explicitly, define shared values once, and use `merge()` only for settings with distinct keys.

   - **Good** Set `vmid = module.vm.vmid` directly and reuse one retention value across backup jobs.
   - **Bad** Override `vmid` inside `merge()` and repeat a retention value in every backup job.

3. Check whether a provider offers fields or resources for a setting before adding a configuration file.

   - **Good** Set backup frequency and retention through provider fields so an OpenTofu plan can show changes to each setting.
   - **Bad** Upload a YAML file for backup frequency and retention when provider fields already support both.

4. Keep each configuration format in its own file and use OpenTofu resources to install those files when possible.

   - **Good** Store service settings in `service.yaml.tftpl` and pass its rendered contents to a provider resource.
   - **Bad** Embed a full YAML document in a `.tf` file and add a shell script to install it.

5. When a format supports comments, start each file written by hand with one plain sentence that explains what it defines, who uses it, and why it exists, without definite articles.

   - **Good** `# This file defines a private network that acme.inc clusters use to connect to their databases.`
   - **Bad** `# Set network options.`

6. Check providers and images for current releases and use each `agoodkind` dependency’s latest published release.

   - **Good** Download an internal tool’s latest published binary and check for a current provider release before updating.
   - **Bad** Hardcode an internal tool’s commit SHA and copy a provider version from an old example without checking available releases.

7. Validate Configs changes with lint, OpenTofu validation, and a plan for each affected workspace, and keep automated tests out of Configs.

   - **Good** Fix lint findings in source and show an OpenTofu plan that increases VM memory from 4 GB to 8 GB.
   - **Bad** Add a Configs test that searches for `8192`, skip planning, and edit a lint baseline to hide a finding.

8. Handle one-time removals and state moves during a reviewed cutover and keep only current desired infrastructure in OpenTofu configuration.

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

   - **Bad** Replace its resource block with a permanent record of its removal.

     ```hcl
     removed {
       from = cloudflare_dns_record.old_status

       lifecycle {
         destroy = true
       }
     }
     ```

   If a resource must stay live when OpenTofu stops managing it, use two PRs:

     1. Replace its resource block with `removed` and set `destroy = false` in PR 1, then apply and check that OpenTofu no longer tracks it and it still exists.
     2. Delete that `removed` block in PR 2 after both checks pass.

   If a resource or module needs a new OpenTofu address, use two PRs:

     1. Change the address and add a `moved` block in PR 1.
     2. After PR 1 applies successfully, verify that every affected workspace tracks the same resources at their new addresses. Open PR 2 to remove the `moved` block.

9. Each PR that changes deployment configuration must support an automatic OpenTofu apply after merge. Supply all required values through the merged configuration or the workspace’s preconfigured inputs and credentials. Give each rollout stage its own PR and verify that its apply succeeds before merging the next stage.

   - **Good** Merge a PR that starts the first K3s server. After its apply succeeds, merge a second PR that joins the other servers.
   - **Bad** Merge one PR and require an operator to run it twice with different `-var` arguments.

## Workspace scope

- Give each independent application deployment its own OpenTofu root, encrypted state, and state lock, with host placement as a configuration input.

  - **Good** In this fictional rename, Acme gives QA and production separate workspaces and keeps host placement in configuration.

    | What changes | Old name | New name |
    | --- | --- | --- |
    | Acme production workspace | `hostabc/acme-prod` | `acme/prod` |
    | Acme QA workspace | `hostxyz/acme-qa` | `acme/qa` |
    | Proxmox node | `hostabc` | `proxmox-01` |
    | Shared host workspace | `hostabc/host` | `proxmox-01/host` |

  - **Bad** Put Acme QA and production in one workspace and deploy QA with `-target`.

- Keep shared networking, storage, and permissions in a host workspace, and give shared services their own workspaces.

  - **Good** Manage a shared bridge in `host-a/host` and shared DNS records in `shared/dns`.
  - **Bad** Make Shop QA own a network bridge and DNS zone that production also uses.

- Pass nonsecret inputs explicitly and limit each plan and apply to its selected workspace.

  - **Good** Pass a bridge name to `host-a/shop-qa` as an input and plan only that workspace.
  - **Bad** Plan `host-a/host` along with Shop QA just to find a bridge name.

- Give each managed setting one OpenTofu resource as its owner.

  - **Good** Set Shop QA VM memory in its VM resource.
  - **Bad** Set memory for that same VM in both a VM resource and a separate guest configuration resource.

- Keep guest creation, disks, base setup, and services in each app environment’s workspace.

  - **Good** Create and configure Shop QA’s VM, disks, and services in `host-a/shop-qa`.
  - **Bad** Create Shop QA’s VM in `host-a/host` and configure its services in `host-a/shop-qa`.

- When moving resources between workspaces, verify that resource IDs and planned actions match before and after transfer.

  - **Good** Verify that Shop QA keeps its VM ID and that plans before and after a state transfer both propose zero changes.
  - **Bad** Accept a workspace move even though OpenTofu plans to replace Shop QA’s existing VM.

## Credential scope

**Scope a credential to what it controls. Keep deployment location separate.**

- Application credentials belong to an **app and environment**.
- Infrastructure credentials belong to a **specific cluster**.
- State credentials belong to an **OpenTofu workspace**.
- Shared tooling credentials belong to the **tool or service**.
- Addresses and connection settings belong in **configuration**.

Name application credentials by app and environment so moving an app to another host does not require renaming its credentials.
