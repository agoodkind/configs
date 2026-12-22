# This file reads 1Password credentials that xr11 uses to authenticate with Proxmox, SSH, ACME, and SMTP2GO.

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_xr11.id
  title = "api-token"
}

ephemeral "onepassword_item" "proxmox_access_api_token" {
  vault = module.vault_proxmox_xr11.id
  title = "access-api-token"
}

ephemeral "onepassword_item" "acme_cloudflare_token" {
  vault = module.vault_proxmox_xr11.id
  title = "acme-cloudflare-token"
}

locals {
  deployment_key_title = "deployment-ssh-p384"
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.vault_proxmox_xr11.id
  title = local.deployment_key_title
}

data "onepassword_item" "deployment_ssh_key" {
  vault = module.vault_proxmox_xr11.id
  title = local.deployment_key_title
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.vault_smtp2go_shared.id
  title = "api-key"
}

locals {
  token_separator  = "="
  api_token        = "${module.contracts.proxmox_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_api_token.password}"
  access_api_token = "${module.contracts.proxmox_access_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_access_api_token.password}"
}
