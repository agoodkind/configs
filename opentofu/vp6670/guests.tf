# This file defines host inventory and Proxmox token locals that vp6670 passes to providers and resources.

locals {
  inventory             = module.inventory
  host                  = local.inventory.host
  api_token             = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"
  lookup_default        = ""
  retired_terrakube_vf  = 3
  retired_terrakube_mac = "bc:24:11:00:01:26"
  retired_vf_driver     = "vfio-pci"
}
