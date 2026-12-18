# This file defines K3s version, checksum, network, and registry settings that terrakube/service passes to module.k3s.

locals {
  k3s_initial_server = "terrakube"
  k3s_version        = "v1.37.4+k3s1"
  k3s_sha256         = "ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107"
  k3s_artifact = {
    version = local.k3s_version
    url     = "https://github.com/k3s-io/k3s/releases/download/${replace(local.k3s_version, "+", "%2B")}/k3s"
    sha256  = local.k3s_sha256
  }
  cluster_network = {
    pod_cidr     = "fd42:7466:1::/56"
    service_cidr = "fd42:7466:2::/112"
    dns_address  = "fd42:7466:2::a"
    ipv4 = {
      pod_cidr     = "10.42.0.0/16"
      service_cidr = "10.43.0.0/16"
    }
  }
  k3s_snapshots_enabled    = false
  k3s_server_token         = trimspace(ephemeral.onepassword_item.k3s_server_token.password)
  k3s_server_token_version = 1
  k3s_registry_credentials = {
    username = "agoodkind"
    token    = ephemeral.onepassword_item.ghcr_pull_token.password
  }
  k3s_registry_credentials_version = 1
}
