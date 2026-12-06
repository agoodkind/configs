ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults["proxmox-vp6670"]
  title = "api-token"
}

ephemeral "onepassword_item" "s3_access_key" {
  vault = module.contracts.onepassword_vaults["seaweedfs-prod"]
  title = "s3-access-key"
}

ephemeral "onepassword_item" "s3_secret_key" {
  vault = module.contracts.onepassword_vaults["seaweedfs-prod"]
  title = "s3-secret-key"
}
