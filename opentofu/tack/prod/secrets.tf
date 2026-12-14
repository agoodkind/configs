# This file declares ephemeral 1Password secret lookups that tack/prod passes to Proxmox, Kubernetes, and Helm resources.

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "api-token"
}

ephemeral "onepassword_item" "k8s_deployer_token" {
  vault = module.contracts.onepassword_vaults.kubernetes_tack_prod
  title = "k8s-deployer-token-collingwood"
}

ephemeral "onepassword_item" "fdb_bootstrap" {
  vault = module.contracts.onepassword_vaults.kubernetes_tack_prod
  title = "fdb-bootstrap"
}

ephemeral "onepassword_item" "search_ca" {
  vault = module.contracts.onepassword_vaults.kubernetes_tack_prod
  title = "search-ca"
}

ephemeral "onepassword_item" "database_url" {
  vault = module.contracts.onepassword_vaults.tack_prod
  title = "k3s-database-url"
}

ephemeral "onepassword_item" "audit_operator_dsn" {
  vault = module.contracts.onepassword_vaults.tack_prod
  title = "k3s-audit-operator-dsn"
}

ephemeral "onepassword_item" "search_password" {
  vault = module.contracts.onepassword_vaults.tack_prod
  title = "search-password"
}

ephemeral "onepassword_item" "search_cursor_key" {
  vault = module.contracts.onepassword_vaults.tack_prod
  title = "search-cursor-key"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.contracts.onepassword_vaults.tack_prod
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "tack_tidb_prod_s3_access_key" {
  vault = module.contracts.onepassword_vaults.seaweedfs_prod
  title = "tack-tidb-prod-s3-access-key"
}

ephemeral "onepassword_item" "tack_tidb_prod_s3_secret_key" {
  vault = module.contracts.onepassword_vaults.seaweedfs_prod
  title = "tack-tidb-prod-s3-secret-key"
}
