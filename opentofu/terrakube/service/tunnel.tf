# This file defines Cloudflare Tunnel, ingress rules, wildcard certificate pack, DNS records, and cloudflared settings that terrakube/service uses to publish Terrakube over HTTPS.

locals {
  terrakube_origin_host       = "terrakube-proxy.terrakube.svc.cluster.local."
  tunnel_domain_suffix        = ".cfargotunnel.com"
  tunnel_config_src           = "cloudflare"
  tunnel_fallback             = "http_status:404"
  tunnel_warp_routing         = false
  wildcard_domain_format      = "*.%s"
  cert_type                   = "advanced"
  cert_authority              = "lets_encrypt"
  cert_validation             = "txt"
  cert_validity_days          = 90
  dns_record_type             = "CNAME"
  dns_ttl                     = 1
  dns_proxied                 = true
  cloudflared_name            = "cloudflared"
  cloudflared_token_version   = 1
  cloudflared_connector_count = 1
  automation_vnet_name        = "automation"
  automation_vnet_is_deleted  = false
}

data "cloudflare_zero_trust_tunnel_cloudflared_virtual_network" "automation" {
  account_id = module.contracts.cloudflare_account_id
  filter = {
    name       = local.automation_vnet_name
    is_deleted = local.automation_vnet_is_deleted
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "terrakube" {
  account_id = module.contracts.cloudflare_account_id
  name       = module.terrakube_contracts.tunnel_name
  config_src = local.tunnel_config_src
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "terrakube" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.terrakube.id
  source     = local.tunnel_config_src
  config = {
    ingress = [
      {
        hostname       = local.dashboard_hostname
        service        = "http://${local.terrakube_origin_host}:8080"
        origin_request = { http_host_header = local.dashboard_hostname }
      },
      {
        hostname       = local.hooks_hostname
        service        = "http://${local.terrakube_origin_host}:8081"
        origin_request = { http_host_header = local.hooks_hostname }
      },
      {
        hostname       = local.api_hostname
        service        = "http://${local.terrakube_origin_host}:8082"
        origin_request = { http_host_header = local.api_hostname }
      },
      {
        hostname       = local.registry_hostname
        service        = "http://${local.terrakube_origin_host}:8083"
        origin_request = { http_host_header = local.registry_hostname }
      },
      {
        service = local.tunnel_fallback
      },
    ]
    warp_routing = { enabled = local.tunnel_warp_routing }
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "terrakube" {
  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.terrakube.id
}

resource "cloudflare_certificate_pack" "terrakube" {
  zone_id               = module.contracts.cloudflare_zones.goodkind_io.id
  type                  = local.cert_type
  hosts                 = local.terrakube_cert_hosts
  certificate_authority = local.cert_authority
  validation_method     = local.cert_validation
  validity_days         = local.cert_validity_days
}

resource "cloudflare_dns_record" "terrakube_api" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.api_hostname
  type    = local.dns_record_type
  content = local.terrakube_tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}

resource "cloudflare_dns_record" "terrakube_dashboard" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.dashboard_hostname
  type    = local.dns_record_type
  content = local.terrakube_tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}

resource "cloudflare_dns_record" "terrakube_hooks" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.hooks_hostname
  type    = local.dns_record_type
  content = local.terrakube_tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}

resource "cloudflare_dns_record" "terrakube_registry" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.registry_hostname
  type    = local.dns_record_type
  content = local.terrakube_tunnel_target
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}
