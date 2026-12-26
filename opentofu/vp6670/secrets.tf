# This file selects credentials that vp6670 uses for deployment and host services.

locals {
  proxmox_host_token_title      = "opentofu-host-token"
  proxmox_acme_token_title      = "opentofu-acme-token"
  proxmox_sriov_token_title     = "opentofu-sriov-token"
  proxmox_host_token_principal  = "opentofu@pve!host"
  proxmox_acme_token_principal  = "opentofu@pve!acme"
  proxmox_sriov_token_principal = "opentofu@pve!sriov"
  token_separator               = "="
}

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = local.proxmox_host_token_title
}

ephemeral "onepassword_item" "proxmox_acme_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = local.proxmox_acme_token_title
}

ephemeral "onepassword_item" "proxmox_sriov_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = local.proxmox_sriov_token_title
}

ephemeral "onepassword_item" "proxmox_access_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = "access-api-token"
}

ephemeral "onepassword_item" "acme_cloudflare_token" {
  vault = module.vault_proxmox_vp6670.id
  title = "acme-cloudflare-token"
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.vault_proxmox_vp6670.id
  title = "deployment-ssh-p384"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.vault_smtp2go_shared.id
  title = "api-key"
}
