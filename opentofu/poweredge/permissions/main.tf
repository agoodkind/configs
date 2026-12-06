terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox  = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.4" }
  }
}

variable "vault_tofu_state_passphrase" {
  type      = string
  sensitive = true
}

variable "vault_poweredge_proxmox_root_password" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "vault_poweredge_pve_token_secret" {
  type      = string
  sensitive = true
  ephemeral = true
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
  password = var.vault_poweredge_proxmox_root_password
}

provider "pveguest" {
  nodes = {
    poweredge = {
      endpoint  = local.api_endpoint
      api_token = "${module.contracts.proxmox_token_principal}=${var.vault_poweredge_pve_token_secret}"
      insecure  = false
    }
  }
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
  node_path   = "/nodes/poweredge"
  kernel_role = "ScopedKernelModules"

  # A user with another role on this node cannot inherit the kernel role from /.
  node_overrides_root = anytrue([
    for acl in data.proxmox_virtual_environment_user.automation.acl :
    acl.path == local.node_path && !contains([local.kernel_role, "ScopedAcmeCertificate"], acl.role_id)
  ])
}

resource "proxmox_acl" "kernel_modules" {
  count = local.node_overrides_root ? 1 : 0

  path      = local.node_path
  user_id   = data.proxmox_virtual_environment_user.automation.user_id
  role_id   = local.kernel_role
  propagate = true
}

resource "proxmox_acl" "acme_certificate" {
  count = local.node_overrides_root ? 1 : 0

  path      = local.node_path
  user_id   = data.proxmox_virtual_environment_user.automation.user_id
  role_id   = "ScopedAcmeCertificate"
  propagate = true
}

data "pveguest_host_kernel_modules" "automation" {
  node       = "poweredge"
  depends_on = [proxmox_acl.kernel_modules]
}

output "kernel_modules" {
  description = "Persistent kernel modules read with the automation account."
  value       = data.pveguest_host_kernel_modules.automation.modules
}
