# This file selects credentials that vp6670-infra uses for Proxmox API access and guest mail relay configuration.

locals {
  proxmox_host_token_title      = "opentofu-host-token"
  proxmox_sriov_token_title     = "opentofu-sriov-token"
  proxmox_host_token_principal  = "opentofu@pve!host"
  proxmox_sriov_token_principal = "opentofu@pve!sriov"
}

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = local.proxmox_host_token_title
}

ephemeral "onepassword_item" "proxmox_sriov_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = local.proxmox_sriov_token_title
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.vault_proxmox_vp6670.id
  title = "deployment-ssh-p384"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.vault_smtp2go_shared.id
  title = "api-key"
}
