# This file defines Cloudflare Tunnel, ingress rules, DNS record, certificate pack, and cloudflared settings that secrets/service uses to publish OpenBao over HTTPS.

locals {
  tunnel_domain_suffix        = ".cfargotunnel.com"
  tunnel_origin_host          = "secrets.secrets.svc.cluster.local."
  tunnel_origin_port          = 8200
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
  cloudflared_image           = "docker.io/cloudflare/cloudflared:2026.12.2@sha256:1984c699f48667554b8249e4f4953bf3d217ec20a9f6974a3770fb79712087e4"
  cloudflared_token_version   = 1
  cloudflared_connector_count = 1
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "secrets" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.tunnel_name
  config_src = local.tunnel_config_src
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "secrets" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.secrets.id
  source     = local.tunnel_config_src
  config = {
    ingress = [
      {
        hostname       = local.secrets_hostname
        service        = local.tunnel_origin_url
        origin_request = { http_host_header = local.secrets_hostname }
      },
      {
        service = local.tunnel_fallback
      },
    ]
    warp_routing = { enabled = local.tunnel_warp_routing }
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "secrets" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.secrets.id
}

resource "cloudflare_certificate_pack" "secrets" {
  zone_id               = module.contracts.cloudflare_zones.goodkind_io.id
  type                  = local.cert_type
  hosts                 = local.secrets_cert_hosts
  certificate_authority = local.cert_authority
  validation_method     = local.cert_validation
  validity_days         = local.cert_validity_days
}

resource "cloudflare_dns_record" "secrets" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.secrets_hostname
  type    = local.dns_record_type
  content = local.secrets_tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}
