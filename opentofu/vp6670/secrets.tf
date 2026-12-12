ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "api-token"
}

ephemeral "onepassword_item" "proxmox_access_api_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "access-api-token"
}

ephemeral "onepassword_item" "acme_cloudflare_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "acme-cloudflare-token"
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "deployment-ssh-key"
}

data "onepassword_item" "deployment_ssh_key" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "deployment-ssh-key"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.contracts.onepassword_vaults.smtp2go_shared
  title = "api-key"
}
