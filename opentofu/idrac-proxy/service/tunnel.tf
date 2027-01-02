# This file defines Cloudflare Tunnel, ingress rules, and proxied DNS CNAME records that publish Collingwood Dell iDRAC consoles through idrac-proxy.

locals {
  tunnel_name                 = "idrac-proxy"
  tunnel_config_src           = "cloudflare"
  tunnel_fallback             = "http_status:404"
  tunnel_warp_routing         = false
  tunnel_domain_suffix        = ".cfargotunnel.com"
  origin_service_url          = "http://idrac-proxy-app.idrac-proxy.svc.cluster.local:8080"
  dns_record_type             = "CNAME"
  dns_ttl                     = 1
  dns_proxied                 = true
  cloudflared_name            = "cloudflared"
  cloudflared_token_version   = 1
  cloudflared_connector_count = 1
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "idrac_proxy" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.tunnel_name
  config_src = local.tunnel_config_src
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "idrac_proxy" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.idrac_proxy.id
  source     = local.tunnel_config_src

  config = {
    ingress      = local.tunnel_ingress_rules
    warp_routing = { enabled = local.tunnel_warp_routing }
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "idrac_proxy" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.idrac_proxy.id
}

resource "cloudflare_dns_record" "idrac_proxy" {
  for_each = local.idrac_hostnames

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = each.value
  type    = local.dns_record_type
  content = local.tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}
