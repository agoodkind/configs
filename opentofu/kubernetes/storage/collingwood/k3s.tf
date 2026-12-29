# This file defines K3s version, dual-stack network CIDRs, API hostname formatting, and OIDC settings that kubernetes/storage/collingwood passes to module.k3s.

locals {
  k3s_initial_server       = "storage-k3s-1"
  k3s_taint_control_plane  = false
  k3s_ca_hash              = "1f9d64e536299108ecc140671d9bc1e2e2dd9a37bc4d8025e373f27f34edfbf9"
  k3s_api_subdomain_prefix = "storage-k8s"
  k3s_api_hostname_format  = "%s.%s"
  k3s_version              = "v1.37.4+k3s1"
  k3s_sha256               = "ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107"
  k3s_download_url_format  = "https://github.com/k3s-io/k3s/releases/download/%s/k3s"
  k3s_url_plus_search      = "+"
  k3s_url_plus_replacement = "%2B"
  k3s_snapshots_enabled    = false
  k3s_enable_servicelb     = true
  topology_zone_label      = "topology.kubernetes.io/zone"
  quorum_taint_key         = "storage.goodkind.io/role"
  quorum_taint_value       = "quorum"
  quorum_taint_effect      = "NoSchedule"
  quorum_taint_force       = true

  k3s_pod_cidr      = "fd42:7374:6f72:100::/56"
  k3s_service_cidr  = "fd42:7374:6f72:200::/112"
  k3s_dns_address   = "fd42:7374:6f72:200::a"
  k3s_ipv4_pod_cidr = "10.42.0.0/16"
  k3s_ipv4_svc_cidr = "10.43.0.0/16"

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

resource "kubernetes_node_taint" "quorum" {
  metadata {
    name = local.storage_k3s_3.hostname
  }

  taint {
    key    = local.quorum_taint_key
    value  = local.quorum_taint_value
    effect = local.quorum_taint_effect
  }

  force = local.quorum_taint_force

  depends_on = [module.k3s]
}
