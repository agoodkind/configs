# This file defines production Tack application inputs for module.workloads.

locals {
  ghcr_registry_url     = "oci://ghcr.io"
  ghcr_username         = "agoodkind"
  tack_chart_repository = "oci://ghcr.io/agoodkind"
  tack_chart_version    = "0.1.0-sha.${local.release.commit}"
  tack_namespace        = module.tack_application_contract.identity.namespace
  tack_app_identity     = module.tack_application_contract.identity.name
  tack_app_secret_name  = "${local.tack_app_identity}-secrets"
  tack_ledger_ca_pem    = file("${path.module}/files/ledger-ca.crt")

  tack_secret_versions = {
    database_url       = 1
    audit_operator_dsn = 1
    search_password    = 1
    search_cursor_key  = 1
    search_ca          = 1
    fdb_bootstrap      = 1
  }

  tack_secret_revision = sum(values(local.tack_secret_versions))

  tack_ledger_hosts = [
    {
      ip        = local.inventory.guests.tack-data1.address
      hostnames = ["yb1"]
    },
    {
      ip        = local.inventory.guests.tack-data2.address
      hostnames = ["yb2"]
    },
    {
      ip        = local.inventory.guests.tack-data3.address
      hostnames = ["yb3"]
    },
  ]

  tack_application = {
    release_name    = "tack"
    chart_name      = "tack"
    environment     = "production"
    sql_backend     = "yugabyte"
    server_image    = local.server_image
    kafka_bootstrap = "[${local.kafka_address}]:29092"
    foundationdb = {
      secret = local.tack_app_secret_name
      key    = "fdb.cluster"
    }
    ledger_ca = {
      config_map_name = "${local.tack_app_identity}-config"
      key             = "ledger-ca.crt"
      pem             = local.tack_ledger_ca_pem
    }
    host_aliases = local.tack_ledger_hosts
    app = {
      enabled              = true
      replicas             = 2
      identity             = local.tack_app_identity
      secret_name          = local.tack_app_secret_name
      secret_revision      = local.tack_secret_revision
      secret_versions_json = jsonencode(local.tack_secret_versions)
      settings = {
        FDB_TRANSACTION_TIMEOUT         = "5s"
        TACK_DATAGEN_ALLOW_TARGET       = ""
        OPENSEARCH_ENDPOINT             = "https://[${local.search.address}]:9200"
        OPENSEARCH_USERNAME             = "tack_runtime"
        OPENSEARCH_PUBLIC_ENABLED       = "true"
        OPENSEARCH_MODEL_REPAIR_ENABLED = "false"
        OPENSEARCH_SHARDS               = "1"
        OPENSEARCH_ROUTING_SHARDS       = "8"
        OPENSEARCH_REPLICAS             = "0"
        OPENSEARCH_SESSION_IDLE_TIMEOUT = "2m"
        LOG_LEVEL                       = "debug"
        LOG_JSON_FILE                   = "-"
        LOG_TEXT_FILE                   = "-"
        LOG_MAX_BACKUPS                 = "0"
        LOG_MAX_AGE_DAYS                = "0"
        LOG_MAX_SIZE_MB                 = "100"
        AUDIT_VALID_SIGNERS             = "ed25519:f04a5d764fecb815"
      }
      resources = {
        requests = {
          cpu    = "250m"
          memory = "256Mi"
        }
        limits = {
          cpu    = "1"
          memory = "1Gi"
        }
      }
    }
    consumer = {
      enabled = false
    }
  }

  tack_app_secret_data = {
    DATABASE_URL          = ephemeral.onepassword_item.database_url.password
    AUDIT_OPERATOR_DSN    = ephemeral.onepassword_item.audit_operator_dsn.password
    OPENSEARCH_PASSWORD   = ephemeral.onepassword_item.search_password.password
    OPENSEARCH_CURSOR_KEY = ephemeral.onepassword_item.search_cursor_key.password
    "search-ca.crt"       = ephemeral.onepassword_item.search_ca.file[0].content
    "fdb.cluster"         = ephemeral.onepassword_item.fdb_bootstrap.file[0].content
  }
}
