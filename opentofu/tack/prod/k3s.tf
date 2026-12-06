locals {
  k3s_guest = {
    node      = local.k3s_server.node
    vmid      = local.k3s_server.vmid
    hostname  = local.k3s_server.hostname
    ipv6_cidr = "${local.k3s_server.address}/${module.vp6670.host.guest_prefix_length}"
  }
}

module "k3s" {
  source = "../../modules/platform/k3s"

  guest = local.k3s_guest
  k3s_artifact = {
    version = "v1.37.2+k3s1"
    url     = "https://github.com/k3s-io/k3s/releases/download/v1.37.2%2Bk3s1/k3s"
    sha256  = "265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda"
  }
  cluster_network = {
    pod_cidr     = "fd42:7461:636b:300::/56"
    service_cidr = "fd42:7461:636b:400::/112"
    dns_address  = "fd42:7461:636b:400::a"
  }
  snapshots_enabled = true
  snapshot = {
    endpoint = "[${local.seaweedfs.address}]:8333"
    bucket   = "tack-backups"
    folder   = "k3s/prod"
    region   = "us-east-1"
    insecure = true
  }
  snapshot_credentials = {
    access_key = trimspace(ephemeral.onepassword_item.s3_access_key.password)
    secret_key = trimspace(ephemeral.onepassword_item.s3_secret_key.password)
  }
  snapshot_credentials_version = 1
  server_token                 = trimspace(ephemeral.onepassword_item.k3s_server_token.password)
  server_token_version         = 1
  registry_credentials = {
    username = "agoodkind"
    token    = ephemeral.onepassword_item.ghcr_pull_token.password
  }
  registry_credentials_version = 1
}

module "tack_application" {
  source = "../../modules/tack/application"

  guest                = local.k3s_guest
  identity             = { namespace = "tack", name = "tack-app", port = 8000 }
  application_replicas = 2
  application_strategy = "RollingUpdate"
  application = {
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
      yb1 = module.vp6670.guests.tack-data1.address
      yb2 = module.vp6670.guests.tack-data2.address
      yb3 = module.vp6670.guests.tack-data3.address
    }
    ledger_ca_pem = file("${path.module}/files/ledger-ca.crt")
  }
  application_secrets = {
    database_url       = ephemeral.onepassword_item.database_url.password
    audit_operator_dsn = ephemeral.onepassword_item.audit_operator_dsn.password
    search_password    = ephemeral.onepassword_item.search_password.password
    search_cursor_key  = ephemeral.onepassword_item.search_cursor_key.password
    search_ca          = ephemeral.onepassword_item.search_ca.file[0].content
    fdb_bootstrap      = ephemeral.onepassword_item.fdb_bootstrap.file[0].content
  }
  application_secret_versions = {
    database_url       = 1
    audit_operator_dsn = 1
    search_password    = 1
    search_cursor_key  = 1
    search_ca          = 1
    fdb_bootstrap      = 1
  }

  depends_on = [module.k3s, pveguest_systemd_unit.kafka_listener, pveguest_systemd_unit.search_firewall]
}
