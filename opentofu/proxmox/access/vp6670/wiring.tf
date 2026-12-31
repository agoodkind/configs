# This file wires global contracts, vp6670 host metadata, secrets contracts, and proxmox/access module for proxmox/access/vp6670.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "host_inventory" {
  source = "../../../hosts/collingwood/vp6670/host"
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  # Changes to VM inventory must never grant access to additional machines.
  scoped_tokens = merge(local.tokens, {
    (local.guest_token_key) = {
      comment       = local.guest_token_comment
      item_title    = local.guest_token_item
      token_version = local.guest_token_version
      acls = {
        for vmid in local.guest_vm_ids : tostring(vmid) => {
          path      = format(local.guest_vm_path_format, vmid)
          role_id   = proxmox_virtual_environment_role.workload_guests.role_id
          propagate = local.guest_propagate
        }
      }
    }
  })

  secrets_kv_mount = module.secrets_contracts.kv_mount
  vault_role_id    = trimspace(var.vault_role_id)
  vault_secret_id  = trimspace(var.vault_secret_id)
  access_api_token = format(
    local.token_format,
    module.contracts.proxmox_access_token_principal,
    trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_access_api_token.data.value)),
  )
}

module "access" {
  source = "../../../modules/proxmox/access"

  secrets_kv_mount = local.secrets_kv_mount
  secret_prefix    = local.kv_prefix
  pools            = local.pools
  user_acls        = local.user_acls
  tokens           = local.scoped_tokens
  oidc_admin_email = module.contracts.cloudflare_owner_email
}
