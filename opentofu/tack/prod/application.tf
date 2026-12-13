# This file defines Kubernetes Secret, ConfigMap, and Helm release resources that tack/prod uses to deploy Tack on Collingwood K3s.

locals {
  ghcr_registry_url     = "oci://ghcr.io"
  ghcr_username         = "agoodkind"
  tack_chart_repository = "oci://ghcr.io/agoodkind"
  tack_chart_name       = "tack"
  tack_chart_version    = "0.1.0-sha.29d1f9d431d56925e4b47e63240910a5a3a0284c"
  tack_release_name     = "tack"
  tack_namespace        = module.tack_application_contract.identity.namespace
  tack_app_identity     = module.tack_application_contract.identity.name
  tack_app_replicas     = 2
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
}

resource "kubernetes_secret_v1" "tack_app_secrets" {
  metadata {
    name      = "${local.tack_app_identity}-secrets"
    namespace = local.tack_namespace
  }

  data_wo = {
    DATABASE_URL          = ephemeral.onepassword_item.database_url.password
    AUDIT_OPERATOR_DSN    = ephemeral.onepassword_item.audit_operator_dsn.password
    OPENSEARCH_PASSWORD   = ephemeral.onepassword_item.search_password.password
    OPENSEARCH_CURSOR_KEY = ephemeral.onepassword_item.search_cursor_key.password
    "search-ca.crt"       = ephemeral.onepassword_item.search_ca.file[0].content
    "fdb.cluster"         = ephemeral.onepassword_item.fdb_bootstrap.file[0].content
  }
  data_wo_revision = local.tack_secret_revision
}

resource "kubernetes_config_map_v1" "tack_app_config" {
  metadata {
    name      = "${local.tack_app_identity}-config"
    namespace = local.tack_namespace
  }

  data = {
    "ledger-ca.crt" = local.tack_ledger_ca_pem
  }
}

resource "helm_release" "tack" {
  name       = local.tack_release_name
  namespace  = local.tack_namespace
  repository = local.tack_chart_repository
  chart      = local.tack_chart_name
  version    = local.tack_chart_version
  atomic     = true
  wait       = true

  values = [
    templatefile("${path.module}/files/tack-values.yaml.tftpl", {
      server_image    = local.server_image
      kafka_bootstrap = "[${local.kafka_address}]:29092"
      search_endpoint = "https://[${local.search.address}]:9200"
      replicas        = local.tack_app_replicas
      app_identity    = local.tack_app_identity
      app_secret      = kubernetes_secret_v1.tack_app_secrets.metadata[0].name
      ledger_ca_cm    = kubernetes_config_map_v1.tack_app_config.metadata[0].name
      secret_versions = jsonencode(local.tack_secret_versions)
      ledger_ca_hash  = sha256(local.tack_ledger_ca_pem)
      host_aliases    = local.tack_ledger_hosts
    })
  ]

  depends_on = [pveguest_systemd_unit.kafka_listener]
}
