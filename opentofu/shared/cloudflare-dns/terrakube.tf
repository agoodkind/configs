# This file defines a certificate pack and DNS records that shared/cloudflare-dns uses to publish Terrakube over HTTPS.

data "cloudflare_zero_trust_tunnel_cloudflared" "terrakube" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  filter = {
    name       = module.contracts.terrakube_tunnel_names.prod
    is_deleted = false
  }
}

locals {
  terrakube_domain             = "tf.infra.${module.contracts.root_domain}"
  terrakube_dashboard_hostname = "dashboard.${local.terrakube_domain}"
  terrakube_hooks_hostname     = "hooks.${local.terrakube_domain}"
  terrakube_tunnel_target      = "${data.cloudflare_zero_trust_tunnel_cloudflared.terrakube.id}.cfargotunnel.com"
}

resource "cloudflare_certificate_pack" "terrakube" {
  provider              = cloudflare.certificates
  zone_id               = local.cloudflare_zone_ids["goodkind.io"]
  type                  = "advanced"
  hosts                 = ["goodkind.io", "*.${local.terrakube_domain}"]
  certificate_authority = "lets_encrypt"
  validation_method     = "txt"
  validity_days         = 90
}

resource "cloudflare_dns_record" "terrakube_dashboard" {
  provider = cloudflare.dns

  zone_id = local.cloudflare_zone_ids["goodkind.io"]
  name    = local.terrakube_dashboard_hostname
  type    = "CNAME"
  content = local.terrakube_tunnel_target
  ttl     = 1
  proxied = true
}

resource "cloudflare_dns_record" "terrakube_hooks" {
  provider = cloudflare.dns

  zone_id = local.cloudflare_zone_ids["goodkind.io"]
  name    = local.terrakube_hooks_hostname
  type    = "CNAME"
  content = local.terrakube_tunnel_target
  ttl     = 1
  proxied = true
}
