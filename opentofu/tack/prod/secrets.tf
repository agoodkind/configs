# This file declares ephemeral OpenBao secret lookups that tack/prod passes to Kubernetes and Helm resources.

locals {
  k8s_deployer_token_path           = "kubernetes_tack_prod/k8s-deployer-token-collingwood"
  search_password_path              = "tack_prod/search-password"
  search_cursor_key_path            = "tack_prod/search-cursor-key"
  ghcr_pull_token_path              = "tack_prod/ghcr-pull-token"
  s3_access_key_path                = "seaweedfs_prod/s3-access-key"
  s3_secret_key_path                = "seaweedfs_prod/s3-secret-key"
  tack_tidb_prod_s3_access_key_path = "seaweedfs_prod/tack-tidb-prod-s3-access-key"
  tack_tidb_prod_s3_secret_key_path = "seaweedfs_prod/tack-tidb-prod-s3-secret-key"
  tidb_app_dsn_path                 = "tack_prod/tidb-app-dsn"
  tidb_audit_writer_dsn_path        = "tack_prod/tidb-audit-writer-dsn"
  tidb_audit_publisher_dsn_path     = "tack_prod/tidb-audit-publisher-dsn"
  audit_signing_key_path            = "tack_prod/audit-signing-key"
}

ephemeral "vault_kv_secret_v2" "k8s_deployer_token" {
  mount = local.secrets_kv_mount
  name  = local.k8s_deployer_token_path
}

ephemeral "vault_kv_secret_v2" "search_password" {
  mount = local.secrets_kv_mount
  name  = local.search_password_path
}

ephemeral "vault_kv_secret_v2" "search_cursor_key" {
  mount = local.secrets_kv_mount
  name  = local.search_cursor_key_path
}

ephemeral "vault_kv_secret_v2" "ghcr_pull_token" {
  mount = local.secrets_kv_mount
  name  = local.ghcr_pull_token_path
}

ephemeral "vault_kv_secret_v2" "s3_access_key" {
  mount = local.secrets_kv_mount
  name  = local.s3_access_key_path
}

ephemeral "vault_kv_secret_v2" "s3_secret_key" {
  mount = local.secrets_kv_mount
  name  = local.s3_secret_key_path
}

ephemeral "vault_kv_secret_v2" "tack_tidb_prod_s3_access_key" {
  mount = local.secrets_kv_mount
  name  = local.tack_tidb_prod_s3_access_key_path
}

ephemeral "vault_kv_secret_v2" "tack_tidb_prod_s3_secret_key" {
  mount = local.secrets_kv_mount
  name  = local.tack_tidb_prod_s3_secret_key_path
}

ephemeral "vault_kv_secret_v2" "tidb_app_dsn" {
  mount = local.secrets_kv_mount
  name  = local.tidb_app_dsn_path
}

ephemeral "vault_kv_secret_v2" "tidb_audit_writer_dsn" {
  mount = local.secrets_kv_mount
  name  = local.tidb_audit_writer_dsn_path
}

ephemeral "vault_kv_secret_v2" "tidb_audit_publisher_dsn" {
  mount = local.secrets_kv_mount
  name  = local.tidb_audit_publisher_dsn_path
}

ephemeral "vault_kv_secret_v2" "audit_signing_key" {
  mount = local.secrets_kv_mount
  name  = local.audit_signing_key_path
}
