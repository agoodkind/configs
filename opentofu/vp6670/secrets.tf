ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults["proxmox-vp6670"]
  title = "api-token"
}

ephemeral "onepassword_item" "acme_cloudflare_token" {
  vault = module.contracts.onepassword_vaults["proxmox-vp6670"]
  title = "acme-cloudflare-token"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.contracts.onepassword_vaults["smtp2go-shared"]
  title = "api-key"
}
