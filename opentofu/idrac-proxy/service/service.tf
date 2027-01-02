# This file defines a Helm release that idrac-proxy/service deploys inside namespace idrac-proxy.

locals {
  k8s_api_endpoint     = "https://control-k8s.vmnet.collingwood.goodkind.io:6443"
  namespace            = "idrac-proxy"
  app_name             = "idrac-proxy"
  fullname_override    = "idrac-proxy-app"
  chart_repository     = "oci://ghcr.io/agoodkind"
  chart_name           = "idrac-proxy"
  image_repository     = "ghcr.io/agoodkind/idrac-proxy"
  image_tag            = "latest"
  image_pull_policy    = "Always"
  cloudflared_image    = "docker.io/cloudflare/cloudflared:2026.12.2@sha256:1984c699f48667554b8249e4f4953bf3d217ec20a9f6974a3770fb79712087e4"
  team_domain          = "goodkind-io.cloudflareaccess.com"
  listen_addr          = ":8080"
  service_port         = 8080
  replicas             = 1
  hosts_dir            = "../../hosts"
  target_manifest_glob = "*/*/idrac-proxy.yaml"
  path_join_format     = "%s/%s"
  lookup_default       = null
}

resource "helm_release" "idrac_proxy" {
  name       = local.app_name
  namespace  = local.namespace
  repository = local.chart_repository
  chart      = local.chart_name
  values     = [local.helm_values_yaml]

  depends_on = [kubernetes_secret_v1.idrac_proxy]
}
