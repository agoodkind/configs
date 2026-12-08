data "cloudflare_zero_trust_tunnel_cloudflared" "tack_k3s" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  filter = {
    name       = module.contracts.tack_k3s_tunnel_names.prod
    is_deleted = false
  }
}

locals {
  tack_tunnel_target    = "${data.cloudflare_zero_trust_tunnel_cloudflared.tack_k3s.id}.cfargotunnel.com"
  tack_private_hostname = "tack.home.goodkind.io"
}

resource "cloudflare_certificate_pack" "tack_private" {
  provider              = cloudflare.certificates
  zone_id               = module.contracts.cloudflare_zones.goodkind-io.id
  type                  = "advanced"
  hosts                 = [module.contracts.cloudflare_zones.goodkind-io.domain, local.tack_private_hostname]
  certificate_authority = "lets_encrypt"
  validation_method     = "txt"
  validity_days         = 90
}

resource "cloudflare_dns_record" "tack_private" {
  provider = cloudflare.dns
  for_each = toset([local.tack_private_hostname])

  zone_id = module.contracts.cloudflare_zones.goodkind-io.id
  name    = each.key
  type    = "CNAME"
  content = local.tack_tunnel_target
  ttl     = 1
  proxied = true
}

resource "cloudflare_dns_record" "tack_public" {
  provider = cloudflare.dns

  zone_id = module.contracts.cloudflare_zones.goodkind-io.id
  name    = "tack.${module.contracts.cloudflare_zones.goodkind-io.domain}"
  type    = "CNAME"
  content = local.tack_tunnel_target
  ttl     = 1
  proxied = true

  lifecycle {
    prevent_destroy = true
  }
}
