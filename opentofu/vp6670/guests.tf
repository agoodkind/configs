# This file defines host inventory and Proxmox token locals that vp6670 passes to providers and resources.

locals {
  inventory       = module.inventory
  host            = module.host_inventory
  api_token       = ephemeral.onepassword_item.proxmox_api_token.password
  acme_api_token  = ephemeral.onepassword_item.proxmox_acme_api_token.password
  sriov_api_token = ephemeral.onepassword_item.proxmox_sriov_api_token.password
  lookup_default  = ""
}
