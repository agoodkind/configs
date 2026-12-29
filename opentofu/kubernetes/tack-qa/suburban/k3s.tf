# This file defines K3s, registry, deployer token, TiDB Operator version, and FoundationDB operator backup settings that kubernetes/tack-qa/suburban supplies to providers, module.k3s, and module.tack_cluster.

locals {
  k3s_initial_server = "tack-qa-k3s-1"
  k3s_ca_hash        = "c0fee1cb1505467e2c1d61e97b311f88e62f8b4554b659a9283683e36d69c901"
  k3s_tls_sans       = ["tack-qa-k8s.${module.site.networks.vmnet.domain}"]
  k3s_version        = "v1.37.4+k3s1"
  k3s_sha256         = "ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107"
  k3s_artifact = {
    version = local.k3s_version
    url     = "https://github.com/k3s-io/k3s/releases/download/${replace(local.k3s_version, "+", "%2B")}/k3s"
    sha256  = local.k3s_sha256
  }
  k3s_cluster_network = {
    pod_cidr     = "fd42:7461:636b:100::/56"
    service_cidr = "fd42:7461:636b:200::/112"
    dns_address  = "fd42:7461:636b:200::a"
  }
  k3s_snapshots_enabled        = true
  k3s_snapshot_endpoint_format = "%s:%d"
  k3s_snapshot_port            = 8333
  k3s_snapshot = {
    endpoint = local.k3s_snapshot_endpoint
    bucket   = "tack-backups"
    folder   = "k3s/qa"
    region   = "us-east-1"
    insecure = true
  }
  k3s_snapshot_credentials_version = 1
  k3s_server_token_version         = 1
  k3s_registry_username            = "agoodkind"
  k3s_registry_credentials_version = 1
  ghcr_registry_url                = "oci://ghcr.io"
  deployer_token_title             = "k8s-deployer-token-suburban"
  tidb_operator_chart_version      = "1.7.0-alpha.14-sha.de49a43dc464fd62f9f76f0a6e127fc601c90a07"
  fdb_backup = {
    host            = local.fdb_backup_host
    secret_name     = "tack-foundationdb-operator-backup"
    secret_key      = "credentials"
    secret_revision = 1
  }
}
