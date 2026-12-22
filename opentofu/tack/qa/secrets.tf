# This file declares ephemeral 1Password secret lookups that tack/qa passes to Kubernetes and Helm resources.

ephemeral "onepassword_item" "k8s_deployer_token" {
  vault = module.vault_kubernetes_tack_qa.id
  title = "k8s-deployer-token-suburban"
}

ephemeral "onepassword_item" "search_password" {
  vault = module.vault_tack_qa.id
  title = "search-password"
}

ephemeral "onepassword_item" "search_cursor_key" {
  vault = module.vault_tack_qa.id
  title = "search-cursor-key"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.vault_tack_qa.id
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "tack_tidb_qa_s3_access_key" {
  vault = module.vault_seaweedfs_qa.id
  title = "tack-tidb-qa-s3-access-key"
}

ephemeral "onepassword_item" "tack_tidb_qa_s3_secret_key" {
  vault = module.vault_seaweedfs_qa.id
  title = "tack-tidb-qa-s3-secret-key"
}

ephemeral "onepassword_item" "tidb_app_dsn" {
  vault = module.vault_tack_qa.id
  title = "tidb-app-dsn"
}

ephemeral "onepassword_item" "tidb_audit_writer_dsn" {
  vault = module.vault_tack_qa.id
  title = "tidb-audit-writer-dsn"
}

ephemeral "onepassword_item" "tidb_audit_publisher_dsn" {
  vault = module.vault_tack_qa.id
  title = "tidb-audit-publisher-dsn"
}

ephemeral "onepassword_item" "audit_signing_key" {
  vault = module.vault_tack_qa.id
  title = "audit-signing-key"
}
