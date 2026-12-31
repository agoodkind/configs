# This file defines production Tack application inputs for module.workloads.

locals {
  ghcr_registry_url         = "oci://ghcr.io"
  ghcr_username             = "agoodkind"
  tack_chart_repository     = "oci://ghcr.io/agoodkind"
  tack_chart_version        = "0.1.0-sha.${local.release.commit}"
  tack_namespace            = module.tack_application_contract.identity.namespace
  tack_app_identity         = module.tack_application_contract.identity.name
  tack_app_secret_name      = "${local.tack_app_identity}-secrets"
  tack_consumer_secret_name = "${local.tack_app_identity}-consumer-secrets"

  tack_secret_versions = {
    database_url      = 3
    search_password   = 1
    search_cursor_key = 1
  }

  tack_secret_revision = 8

  tack_consumer_secret_versions = {
    audit_consumer_tidb_writer_dsn    = 1
    audit_consumer_tidb_publisher_dsn = 1
    audit_signing_key                 = 1
  }

  tack_consumer_secret_revision = sum(values(local.tack_consumer_secret_versions))

  tack_application = {
    release_name    = "tack"
    chart_name      = "tack"
    environment     = "production"
    server_image    = local.server_image
    ops_image       = local.ops_image
    consumer_image  = local.consumer_image
    kafka_bootstrap = "tack-kafka-kafka-bootstrap.tack.svc.cluster.local:9092"
    foundationdb = {
      config_map = "tack-foundationdb-config"
      key        = "cluster-file"
    }
    opensearch_ca = {
      secret_name = "tack-opensearch-ca"
      key         = "ca.crt"
    }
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
        OPENSEARCH_ENDPOINT             = "https://tack-opensearch.tack.svc.cluster.local:9200"
        OPENSEARCH_USERNAME             = "tack-runtime"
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
      enabled              = true
      replicas             = 1
      secret_name          = local.tack_consumer_secret_name
      secret_revision      = local.tack_consumer_secret_revision
      secret_versions_json = jsonencode(local.tack_consumer_secret_versions)
      resources = {
        requests = {
          cpu    = "100m"
          memory = "128Mi"
        }
        limits = {
          cpu    = "500m"
          memory = "512Mi"
        }
      }
    }
  }

  tack_app_secret_data = {
    DATABASE_URL          = trimspace(tostring(ephemeral.vault_kv_secret_v2.tidb_app_dsn.data.value))
    OPENSEARCH_PASSWORD   = trimspace(tostring(ephemeral.vault_kv_secret_v2.search_password.data.value))
    OPENSEARCH_CURSOR_KEY = trimspace(tostring(ephemeral.vault_kv_secret_v2.search_cursor_key.data.value))
  }

  tack_consumer_secret_data = {
    AUDIT_CONSUMER_TIDB_WRITER_DSN    = trimspace(tostring(ephemeral.vault_kv_secret_v2.tidb_audit_writer_dsn.data.value))
    AUDIT_CONSUMER_TIDB_PUBLISHER_DSN = trimspace(tostring(ephemeral.vault_kv_secret_v2.tidb_audit_publisher_dsn.data.value))
    "audit-signing.pem"               = tostring(ephemeral.vault_kv_secret_v2.audit_signing_key.data.value)
  }
}
