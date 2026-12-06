terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
  }
}

variable "vault_tofu_state_passphrase" {
  type      = string
  sensitive = true
}

provider "onepassword" {}

ephemeral "onepassword_item" "proxmox_xr11_root_password" {
  vault = module.contracts.onepassword_vaults["proxmox-xr11"]
  title = "root-password"
}

module "poweredge_hypervisor" {
  source = "../../modules/poweredge/services/poweredge_hypervisor"
}

locals {
  api_endpoint = "https://${module.poweredge_hypervisor.value.hostname}:8006"
}

provider "proxmox" {
  endpoint = local.api_endpoint
  insecure = false
  username = "root@pam"
  password = ephemeral.onepassword_item.proxmox_xr11_root_password.password
}

module "contracts" {
  source = "../../modules/contracts"
}

module "configuration" {
  source = "../../modules/poweredge/permissions/configuration"
}

data "proxmox_virtual_environment_user" "automation" {
  user_id = module.contracts.shared_vars.proxmox_api_user
}

locals {
  node_path = "/nodes/poweredge"

  node_overrides_root = anytrue([
    for acl in data.proxmox_virtual_environment_user.automation.acl :
    acl.path == local.node_path && acl.role_id != "ScopedAcmeCertificate"
  ])
}

resource "proxmox_acl" "acme_certificate" {
  count = local.node_overrides_root ? 1 : 0

  path      = local.node_path
  user_id   = data.proxmox_virtual_environment_user.automation.user_id
  role_id   = "ScopedAcmeCertificate"
  propagate = true
}
