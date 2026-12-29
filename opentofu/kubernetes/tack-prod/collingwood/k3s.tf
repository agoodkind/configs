# This file defines K3s, registry, deployer token, TiDB Operator version, and FoundationDB operator backup settings that kubernetes/tack-prod/collingwood supplies to providers, module.k3s, and module.tack_cluster.

locals {
  k3s_initial_server      = "tack-k3s-1"
  k3s_taint_control_plane = false
  k3s_ca_hash             = "52b900f9e37376a888cc07797ac015f8e43a408f8d354c27c78c15f4f81cedbe"
  k3s_tls_sans            = ["tack-prod-k8s.${module.site.networks.vmnet.domain}"]
  k3s_version             = "v1.37.4+k3s1"
  k3s_sha256              = "ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107"
  k3s_artifact = {
    version = local.k3s_version
    url     = "https://github.com/k3s-io/k3s/releases/download/${replace(local.k3s_version, "+", "%2B")}/k3s"
    sha256  = local.k3s_sha256
  }
  k3s_cluster_network = {
    pod_cidr     = "fd42:7461:636b:300::/56"
    service_cidr = "fd42:7461:636b:400::/112"
    dns_address  = "fd42:7461:636b:400::a"
  }
  k3s_snapshots_enabled        = true
  k3s_snapshot_endpoint_format = "%s:%d"
  k3s_snapshot_port            = 8333
  k3s_snapshot = {
    endpoint = local.k3s_snapshot_endpoint
    bucket   = "tack-backups"
    folder   = "k3s/prod"
    region   = "us-east-1"
    insecure = true
  }
  k3s_snapshot_credentials_version = 1
  k3s_server_token_version         = 1
  k3s_registry_username            = "agoodkind"
  k3s_registry_credentials_version = 1
  ghcr_registry_url                = "oci://ghcr.io"
  deployer_token_title             = "k8s-deployer-token-collingwood"
  tidb_operator_chart_version      = "1.7.0-alpha.14-sha.de49a43dc464fd62f9f76f0a6e127fc601c90a07"
  fdb_backup = {
    host            = local.fdb_backup_host
    secret_name     = "tack-foundationdb-operator-backup"
    secret_key      = "credentials"
    secret_revision = 1
  }
}

resource "kubernetes_labels" "node_topology" {
  for_each = local.node_labels

  api_version = "v1"
  kind        = "Node"

  metadata {
    name = each.value.hostname
  }

  labels = each.value.labels

  depends_on = [module.k3s]
}
