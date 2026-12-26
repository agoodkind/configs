# This file defines host inventory and Proxmox token locals that vp6670 passes to providers and resources.

locals {
  inventory       = module.inventory
  host            = module.host_inventory
  api_token       = "${local.proxmox_host_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_api_token.password}"
  acme_api_token  = "${local.proxmox_acme_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_acme_api_token.password}"
  sriov_api_token = "${local.proxmox_sriov_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_sriov_api_token.password}"
  lookup_default  = ""
}
