# This file defines Cloudflare Tunnel, ingress rules, DNS records, and cloudflared settings that monitoring/service uses to publish Grafana and HyperDX over HTTPS.

locals {
  tunnel_name                 = "monitoring-collingwood"
  tunnel_domain_suffix        = ".cfargotunnel.com"
  tunnel_config_src           = "cloudflare"
  tunnel_fallback             = "http_status:404"
  tunnel_warp_routing         = false
  grafana_hostname            = "grafana.infra.goodkind.io"
  logs_hostname               = "logs.infra.goodkind.io"
  grafana_origin_service      = "http://grafana.monitoring.svc.cluster.local.:80"
  logs_origin_service         = "http://clickstack-app.monitoring.svc.cluster.local.:3000"
  dns_record_type             = "CNAME"
  dns_ttl                     = 1
  dns_proxied                 = true
  cloudflared_name            = "cloudflared"
  cloudflared_image           = "docker.io/cloudflare/cloudflared:2026.12.2@sha256:1984c699f48667554b8249e4f4953bf3d217ec20a9f6974a3770fb79712087e4"
  cloudflared_token_version   = 1
  cloudflared_connector_count = 1
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "monitoring" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.tunnel_name
  config_src = local.tunnel_config_src
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "monitoring" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.monitoring.id
  source     = local.tunnel_config_src
  config = {
    ingress = [
      {
        hostname       = local.grafana_hostname
        service        = local.grafana_origin_service
        origin_request = { http_host_header = local.grafana_hostname }
      },
      {
        hostname       = local.logs_hostname
        service        = local.logs_origin_service
        origin_request = { http_host_header = local.logs_hostname }
      },
      {
        service = local.tunnel_fallback
      },
    ]
    warp_routing = { enabled = local.tunnel_warp_routing }
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "monitoring" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.monitoring.id
}

resource "cloudflare_dns_record" "grafana" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.grafana_hostname
  type    = local.dns_record_type
  content = local.monitoring_tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}

resource "cloudflare_dns_record" "logs" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.logs_hostname
  type    = local.dns_record_type
  content = local.monitoring_tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}
