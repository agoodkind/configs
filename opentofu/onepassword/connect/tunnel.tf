# This file defines Cloudflare Tunnel, ingress rules, DNS record, certificate pack, and cloudflared settings that onepassword/connect uses to publish Connect over HTTPS.

locals {
  tunnel_name                 = "onepassword-connect"
  tunnel_domain_suffix        = ".cfargotunnel.com"
  tunnel_origin_host          = "onepassword-connect.onepassword-connect.svc.cluster.local."
  tunnel_origin_port          = 8080
  tunnel_origin_url_format    = "http://%s:%d"
  tunnel_config_src           = "cloudflare"
  tunnel_fallback             = "http_status:404"
  tunnel_warp_routing         = false
  cert_type                   = "advanced"
  cert_authority              = "lets_encrypt"
  cert_validation             = "txt"
  cert_validity_days          = 90
  dns_record_type             = "CNAME"
  dns_ttl                     = 1
  dns_proxied                 = true
  cloudflared_name            = "cloudflared"
  cloudflared_image           = "docker.io/cloudflare/cloudflared:2026.12.1@sha256:f982e967f083fdb1c6da08954f21e839e117c269f914ec84bfb364f944788cc7"
  cloudflared_token_version   = 1
  cloudflared_connector_count = 1
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "connect" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.tunnel_name
  config_src = local.tunnel_config_src
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "connect" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.connect.id
  source     = local.tunnel_config_src
  config = {
    ingress = [
      {
        hostname       = local.connect_hostname
        service        = local.tunnel_origin_url
        origin_request = { http_host_header = local.connect_hostname }
      },
      {
        service = local.tunnel_fallback
      },
    ]
    warp_routing = { enabled = local.tunnel_warp_routing }
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "connect" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.connect.id
}

resource "cloudflare_certificate_pack" "connect" {
  zone_id               = module.contracts.cloudflare_zones.goodkind_io.id
  type                  = local.cert_type
  hosts                 = local.connect_cert_hosts
  certificate_authority = local.cert_authority
  validation_method     = local.cert_validation
  validity_days         = local.cert_validity_days
}

resource "cloudflare_dns_record" "connect" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.connect_hostname
  type    = local.dns_record_type
  content = local.connect_tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}
