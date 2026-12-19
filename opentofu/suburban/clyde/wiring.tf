# This file wires shared contracts and Suburban inventory modules that suburban/clyde uses while detaching Clyde resources from state.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "inventory" {
  source = "../../hosts/p8z68"
}

module "vault_proxmox_p8z68_v_lx" {
  source = "../../modules/contracts/vaults/proxmox_p8z68_v_lx"
}

module "vault_smtp2go_shared" {
  source = "../../modules/contracts/vaults/smtp2go_shared"
}
