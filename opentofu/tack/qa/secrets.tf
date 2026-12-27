# This file declares ephemeral OpenBao secret lookups that tack/qa passes to Kubernetes and Helm resources.

locals {
  k8s_deployer_token_path         = "kubernetes_tack_qa/k8s-deployer-token-suburban"
  search_password_path            = "tack_qa/search-password"
  search_cursor_key_path          = "tack_qa/search-cursor-key"
  ghcr_pull_token_path            = "tack_qa/ghcr-pull-token"
  tack_tidb_qa_s3_access_key_path = "seaweedfs_qa/tack-tidb-qa-s3-access-key"
  tack_tidb_qa_s3_secret_key_path = "seaweedfs_qa/tack-tidb-qa-s3-secret-key"
  tidb_app_dsn_path               = "tack_qa/tidb-app-dsn"
  tidb_audit_writer_dsn_path      = "tack_qa/tidb-audit-writer-dsn"
  tidb_audit_publisher_dsn_path   = "tack_qa/tidb-audit-publisher-dsn"
  audit_signing_key_path          = "tack_qa/audit-signing-key"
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

ephemeral "vault_kv_secret_v2" "tack_tidb_qa_s3_access_key" {
  mount = local.secrets_kv_mount
  name  = local.tack_tidb_qa_s3_access_key_path
}

ephemeral "vault_kv_secret_v2" "tack_tidb_qa_s3_secret_key" {
  mount = local.secrets_kv_mount
  name  = local.tack_tidb_qa_s3_secret_key_path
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
