# This file reads 1Password credentials that r640 uses to authenticate with Proxmox, SSH, and SMTP2GO.

locals {
  proxmox_host_token_title   = "opentofu-host-token"
  proxmox_access_token_title = "access-api-token"
  deployment_key_title       = "deployment-ssh-p384"
  smtp2go_api_key_title      = "api-key"
  token_separator            = "="
}

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_r640.id
  title = local.proxmox_host_token_title
}

ephemeral "onepassword_item" "proxmox_access_api_token" {
  vault = module.vault_proxmox_r640.id
  title = local.proxmox_access_token_title
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.vault_proxmox_r640.id
  title = local.deployment_key_title
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.vault_smtp2go_shared.id
  title = local.smtp2go_api_key_title
}
