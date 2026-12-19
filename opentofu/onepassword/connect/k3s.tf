# This file defines K3s version, checksum, network, and registry constants that onepassword/connect passes to module.k3s.

locals {
  k3s_initial_server               = "onepassword-connect"
  k3s_version                      = "v1.37.4+k3s1"
  k3s_sha256                       = "ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107"
  k3s_download_url_format          = "https://github.com/k3s-io/k3s/releases/download/%s/k3s"
  k3s_url_plus_search              = "+"
  k3s_url_plus_replacement         = "%2B"
  k3s_snapshots_enabled            = false
  k3s_server_token_version         = 1
  k3s_registry_username            = "agoodkind"
  k3s_registry_credentials_version = 1

  cluster_network = {
    pod_cidr     = "fd42:6f70:1::/56"
    service_cidr = "fd42:6f70:2::/112"
    dns_address  = "fd42:6f70:2::a"
    ipv4 = {
      pod_cidr     = "10.42.0.0/16"
      service_cidr = "10.43.0.0/16"
    }
  }
}
