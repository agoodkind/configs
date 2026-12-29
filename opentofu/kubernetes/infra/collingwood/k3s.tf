# This file defines K3s version, dual-stack network CIDRs, API endpoint formatting, and registry settings that kubernetes/infra/collingwood passes to providers and module.k3s.

locals {
  k3s_initial_server       = "infra-k3s-1"
  k3s_api_subdomain_prefix = "control-k8s"
  k3s_api_hostname_format  = "%s.%s"
  k3s_api_endpoint_format  = "https://%s:6443"
  k3s_version              = "v1.37.4+k3s1"
  k3s_sha256               = "ad6b0a993104a25431e33689048daa021c446e0dbe084da22ab3efe4cea65107"
  k3s_download_url_format  = "https://github.com/k3s-io/k3s/releases/download/%s/k3s"
  k3s_url_plus_search      = "+"
  k3s_url_plus_replacement = "%2B"

  k3s_cluster_network = {
    pod_cidr     = "fd42:696e:6672:100::/56"
    service_cidr = "fd42:696e:6672:200::/112"
    dns_address  = "fd42:696e:6672:200::a"
    ipv4 = {
      node_cidr    = module.site.networks.vmnet.ipv4
      pod_cidr     = "10.42.0.0/16"
      service_cidr = "10.43.0.0/16"
    }
  }

  k3s_snapshots_enabled            = false
  k3s_server_token_version         = 1
  k3s_registry_username            = "agoodkind"
  k3s_registry_credentials_version = 1

  k3s_oidc = {
    issuer_url = "https://goodkind-io.cloudflareaccess.com/cdn-cgi/access/sso/oidc/ef6c3257853353b5ad5b49edd03256caf2b17606e55143ba04d8d904a1eaea78"
    client_id  = "ef6c3257853353b5ad5b49edd03256caf2b17606e55143ba04d8d904a1eaea78"
  }

  control_plane_taint_key    = "node-role.kubernetes.io/control-plane"
  control_plane_taint_value  = "true"
  control_plane_taint_effect = "NoSchedule"
  control_plane_taint_force  = true
  worker_label_format        = "%s=%s"
  worker_taint_format        = "%s:%s"
}

resource "kubernetes_node_taint" "control_plane" {
  for_each = local.k3s_servers

  metadata {
    name = each.value.hostname
  }

  taint {
    key    = local.control_plane_taint_key
    value  = local.control_plane_taint_value
    effect = local.control_plane_taint_effect
  }

  force = local.control_plane_taint_force

  depends_on = [module.k3s]
}
