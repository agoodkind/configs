# This file declares ephemeral 1Password secret lookups that tack/prod passes to Proxmox, Kubernetes, and Helm resources.

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = "api-token"
}

ephemeral "onepassword_item" "k8s_deployer_token" {
  vault = module.vault_kubernetes_tack_prod.id
  title = "k8s-deployer-token-collingwood"
}

ephemeral "onepassword_item" "fdb_bootstrap" {
  vault = module.vault_kubernetes_tack_prod.id
  title = "fdb-bootstrap"
}

ephemeral "onepassword_item" "search_ca" {
  vault = module.vault_kubernetes_tack_prod.id
  title = "search-ca"
}

ephemeral "onepassword_item" "database_url" {
  vault = module.vault_tack_prod.id
  title = "k3s-database-url"
}

ephemeral "onepassword_item" "audit_operator_dsn" {
  vault = module.vault_tack_prod.id
  title = "k3s-audit-operator-dsn"
}

ephemeral "onepassword_item" "search_password" {
  vault = module.vault_tack_prod.id
  title = "search-password"
}

ephemeral "onepassword_item" "search_cursor_key" {
  vault = module.vault_tack_prod.id
  title = "search-cursor-key"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.vault_tack_prod.id
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "tack_tidb_prod_s3_access_key" {
  vault = module.vault_seaweedfs_prod.id
  title = "tack-tidb-prod-s3-access-key"
}

ephemeral "onepassword_item" "tack_tidb_prod_s3_secret_key" {
  vault = module.vault_seaweedfs_prod.id
  title = "tack-tidb-prod-s3-secret-key"
}

ephemeral "onepassword_item" "tidb_app_dsn" {
  vault = module.vault_tack_prod.id
  title = "tidb-app-dsn"
}

ephemeral "onepassword_item" "tidb_audit_writer_dsn" {
  vault = module.vault_tack_prod.id
  title = "tidb-audit-writer-dsn"
}

ephemeral "onepassword_item" "tidb_audit_publisher_dsn" {
  vault = module.vault_tack_prod.id
  title = "tidb-audit-publisher-dsn"
}

ephemeral "onepassword_item" "tidb_audit_reader_dsn" {
  vault = module.vault_tack_prod.id
  title = "tidb-audit-reader-dsn"
}

ephemeral "onepassword_item" "tidb_audit_redactor_dsn" {
  vault = module.vault_tack_prod.id
  title = "tidb-audit-redactor-dsn"
}

ephemeral "onepassword_item" "tidb_audit_operator_dsn" {
  vault = module.vault_tack_prod.id
  title = "tidb-audit-operator-dsn"
}

ephemeral "onepassword_item" "audit_signing_key" {
  vault = module.vault_tack_prod.id
  title = "audit-signing-key"
}

ephemeral "onepassword_item" "migrator_password" {
  vault = module.vault_tack_prod.id
  title = "migrator-password"
}

resource "kubernetes_secret_v1" "tidb_cutover" {
  metadata {
    name      = "tack-tidb-cutover-secrets"
    namespace = local.tack_namespace
  }

  data_wo = {
    tidb_app_dsn             = ephemeral.onepassword_item.tidb_app_dsn.password
    tidb_audit_writer_dsn    = ephemeral.onepassword_item.tidb_audit_writer_dsn.password
    tidb_audit_publisher_dsn = ephemeral.onepassword_item.tidb_audit_publisher_dsn.password
    tidb_audit_reader_dsn    = ephemeral.onepassword_item.tidb_audit_reader_dsn.password
    tidb_audit_redactor_dsn  = ephemeral.onepassword_item.tidb_audit_redactor_dsn.password
    tidb_audit_operator_dsn  = ephemeral.onepassword_item.tidb_audit_operator_dsn.password
    yb_source_dsn            = "host=${local.inventory.guests.tack-data1.address},${local.inventory.guests.tack-data2.address},${local.inventory.guests.tack-data3.address} port=5433 user=tack_migrator password=${ephemeral.onepassword_item.migrator_password.password} dbname=tack sslmode=verify-full sslrootcert=/etc/tack/ledger-certs/ca.crt connect_timeout=1"
  }

  data_wo_revision = 1
}
