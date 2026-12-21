# This file defines host inventory and Proxmox token locals that vp6670 passes to providers and resources.

locals {
  inventory      = module.inventory
  host           = module.host_inventory
  api_token      = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"
  lookup_default = ""
}
