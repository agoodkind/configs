# This file defines an advanced certificate pack and DNS record that shared/cloudflare-dns uses to publish 1Password Connect over HTTPS.

locals {
  connect_tunnel_domain_suffix = ".cfargotunnel.com"
  connect_cert_type            = "advanced"
  connect_cert_authority       = "lets_encrypt"
  connect_cert_validation      = "txt"
  connect_cert_validity_days   = 90
  connect_dns_record_type      = "CNAME"
  connect_dns_ttl              = 1
  connect_dns_proxied          = true
}

data "cloudflare_zero_trust_tunnel_cloudflared" "onepassword_connect" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  filter = {
    name       = module.onepassword_connect_contracts.tunnel_name
    is_deleted = false
  }
}

resource "cloudflare_certificate_pack" "onepassword_connect" {
  provider              = cloudflare.certificates
  zone_id               = module.contracts.cloudflare_zones.goodkind_io.id
  type                  = local.connect_cert_type
  hosts                 = local.connect_cert_hosts
  certificate_authority = local.connect_cert_authority
  validation_method     = local.connect_cert_validation
  validity_days         = local.connect_cert_validity_days
}

resource "cloudflare_dns_record" "onepassword_connect" {
  provider = cloudflare.dns

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = module.onepassword_connect_contracts.hostname
  type    = local.connect_dns_record_type
  content = local.connect_tunnel_target
  ttl     = local.connect_dns_ttl
  proxied = local.connect_dns_proxied
}
