# This file defines CoreDNS custom ConfigMap settings that kubernetes/tack-prod/collingwood deploys so IPv6-only pods synthesize 64:ff9b::/96 AAAA records.

locals {
  coredns_custom_namespace = "kube-system"
  coredns_custom_name      = "coredns-custom"
  coredns_dns64_key        = "dns64.override"
}

resource "kubernetes_config_map_v1" "coredns_custom" {
  metadata {
    name      = local.coredns_custom_name
    namespace = local.coredns_custom_namespace
  }

  data = {
    (local.coredns_dns64_key) = file("${path.module}/files/dns64.override")
  }

  depends_on = [module.k3s]
}
