# This file configures K3s server binaries, systemd units, registry credentials, and etcd snapshot settings that kubernetes/tack-prod/collingwood manages on Collingwood K3s VMs.

module "k3s" {
  source = "../../../modules/platform/k3s"

  servers        = local.k3s_servers
  initial_server = "tack-k3s-1"
  ca_hash        = "52b900f9e37376a888cc07797ac015f8e43a408f8d354c27c78c15f4f81cedbe"
  tls_sans       = ["k8s.tack-prod.${module.contracts.sites.collingwood.networks.vmnet.domain}"]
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
