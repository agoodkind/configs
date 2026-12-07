ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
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

ephemeral "onepassword_item" "k3s_server_token" {
  vault = module.contracts.onepassword_vaults["kubernetes-tack-prod"]
  title = "k3s-server-token"
}

ephemeral "onepassword_item" "fdb_bootstrap" {
  vault = module.contracts.onepassword_vaults["kubernetes-tack-prod"]
  title = "fdb-bootstrap"
}

ephemeral "onepassword_item" "search_ca" {
  vault = module.contracts.onepassword_vaults["kubernetes-tack-prod"]
  title = "search-ca"
}

ephemeral "onepassword_item" "database_url" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "k3s-database-url"
}

ephemeral "onepassword_item" "audit_operator_dsn" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "k3s-audit-operator-dsn"
}

ephemeral "onepassword_item" "search_password" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "search-password"
}

ephemeral "onepassword_item" "search_cursor_key" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "search-cursor-key"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "ghcr-pull-token"
}
