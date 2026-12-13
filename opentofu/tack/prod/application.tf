# This file defines production Tack application runtime settings, secret versions, and service IP address passed to module.tack_application.

locals {
  tack_application_identity = {
    namespace = "tack"
    name      = "tack-app"
    port      = 8000
  }
  tack_application_cluster_ip = "fd42:7461:636b:400::a864"
  tack_application_replicas   = 2
  tack_application_strategy   = "RollingUpdate"
  tack_application_config = {
    image = local.server_image
    environment = {
      ENV                             = "production"
      PORT                            = "8000"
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
      LOG_MAX_BACKUPS                 = "0"
      LOG_MAX_AGE_DAYS                = "0"
      LOG_MAX_SIZE_MB                 = "100"
      AUDIT_VALID_SIGNERS             = "ed25519:f04a5d764fecb815"
      AUDIT_KAFKA_BROKERS             = "[${local.kafka_address}]:29092"
    }
    ledger_hosts = {
      yb1 = local.inventory.guests.tack-data1.address
      yb2 = local.inventory.guests.tack-data2.address
      yb3 = local.inventory.guests.tack-data3.address
    }
    ledger_ca_pem = file("${path.module}/files/ledger-ca.crt")
  }
  tack_application_secret_versions = {
    database_url       = 1
    audit_operator_dsn = 1
    search_password    = 1
    search_cursor_key  = 1
    search_ca          = 1
    fdb_bootstrap      = 1
  }
}
