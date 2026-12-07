ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "api-token"
}

ephemeral "onepassword_item" "acme_cloudflare_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "acme-cloudflare-token"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.contracts.onepassword_vaults["smtp2go-shared"]
  title = "api-key"
}
