# This file defines a certificate pack and DNS records that shared/cloudflare-dns uses to publish Terrakube over HTTPS.

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

data "cloudflare_zero_trust_tunnel_cloudflared" "terrakube" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  filter = {
    name       = module.terrakube_contracts.prod.tunnel_name
    is_deleted = false
  }
}

locals {
  terrakube_tunnel_target = "${data.cloudflare_zero_trust_tunnel_cloudflared.terrakube.id}.cfargotunnel.com"
}

resource "cloudflare_certificate_pack" "terrakube" {
  provider              = cloudflare.certificates
  zone_id               = module.contracts.cloudflare_zones.goodkind.id
  type                  = "advanced"
  hosts                 = [module.contracts.cloudflare_zones.goodkind.domain, "*.${module.terrakube_contracts.prod.domain}"]
  certificate_authority = "lets_encrypt"
  validation_method     = "txt"
  validity_days         = 90
}

resource "cloudflare_dns_record" "terrakube_dashboard" {
  provider = cloudflare.dns

  zone_id = module.contracts.cloudflare_zones.goodkind.id
  name    = module.terrakube_contracts.prod.dashboard_hostname
  type    = "CNAME"
  content = local.terrakube_tunnel_target
  ttl     = 1
  proxied = true
}

resource "cloudflare_dns_record" "terrakube_hooks" {
  provider = cloudflare.dns

  zone_id = module.contracts.cloudflare_zones.goodkind.id
  name    = module.terrakube_contracts.prod.hooks_hostname
  type    = "CNAME"
  content = local.terrakube_tunnel_target
  ttl     = 1
  proxied = true
}
