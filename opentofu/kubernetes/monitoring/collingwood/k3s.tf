# This file defines K3s version, IPv6-only network CIDRs, API hostname formatting, ServiceLB toggle, and OIDC settings that kubernetes/monitoring/collingwood passes to module.k3s.

locals {
  k3s_initial_server       = "monitoring-k3s-1"
  k3s_taint_control_plane  = false
  k3s_ca_hash              = "9cd95d6646ac0b9827d4502bdc946b91fe261b4df918adc3641f531e8570e4da"
  k3s_api_subdomain_prefix = "monitoring-k8s"
  k3s_api_hostname_format  = "%s.%s"
  k3s_version              = "v1.37.4+k3s1"
  k3s_sha256               = "ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107"
  k3s_download_url_format  = "https://github.com/k3s-io/k3s/releases/download/%s/k3s"
  k3s_url_plus_search      = "+"
  k3s_url_plus_replacement = "%2B"
  k3s_snapshots_enabled    = false
  k3s_enable_servicelb     = true
  topology_zone_label      = "topology.kubernetes.io/zone"

  k3s_pod_cidr     = "fd42:6d6f:6e69:100::/56"
  k3s_service_cidr = "fd42:6d6f:6e69:200::/112"
  k3s_dns_address  = "fd42:6d6f:6e69:200::a"

  k3s_oidc = {
    issuer_url = "https://goodkind-io.cloudflareaccess.com/cdn-cgi/access/sso/oidc/ef6c3257853353b5ad5b49edd03256caf2b17606e55143ba04d8d904a1eaea78"
    client_id  = "ef6c3257853353b5ad5b49edd03256caf2b17606e55143ba04d8d904a1eaea78"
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
