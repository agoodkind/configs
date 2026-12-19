# This file wires shared contracts, hypervisor metadata, and PowerEdge vault references for poweredge/permissions.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "poweredge_hypervisor" {
  source = "../../modules/poweredge/services/poweredge_hypervisor"
}

module "vault_proxmox_xr11" {
  source = "../../modules/contracts/vaults/proxmox_xr11"
}
