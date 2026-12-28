# This file defines an Advanced Certificate Pack and proxied tunnel CNAME records that Cloudflare uses to serve per-host SSO consoles and infrastructure endpoints under *.infra.goodkind.io over HTTPS.

locals {
  infra_wildcard_hostname    = "*.infra.${module.contracts.cloudflare_zones.goodkind_io.domain}"
  infra_cert_type            = "advanced"
  infra_cert_authority       = "lets_encrypt"
  infra_cert_validation      = "txt"
  infra_cert_validity        = 90
  sso_manifest_root_relative = "../.."
  sso_manifest_glob          = "*/**/cloudflare-sso.yaml"
  sso_path_join_format       = "%s/%s"
  sso_empty_map              = {}
  sso_host_tunnel_key        = "host_tunnel"
  sso_tunnel_is_deleted      = false
  sso_tunnel_target_format   = "%s.cfargotunnel.com"
  sso_dns_record_type        = "CNAME"
  sso_dns_ttl                = 1
  sso_dns_proxied            = true
  sso_lookup_default         = null
}

resource "cloudflare_certificate_pack" "infra_wildcard" {
  provider = cloudflare.certificates

  zone_id               = module.contracts.cloudflare_zones.goodkind_io.id
  type                  = local.infra_cert_type
  hosts                 = [module.contracts.cloudflare_zones.goodkind_io.domain, local.infra_wildcard_hostname]
  certificate_authority = local.infra_cert_authority
  validation_method     = local.infra_cert_validation
  validity_days         = local.infra_cert_validity
}

data "cloudflare_zero_trust_tunnel_cloudflared" "sso_hosts" {
  provider = cloudflare.tunnels
  for_each = local.sso_host_tunnel_names

  account_id = module.contracts.cloudflare_account_id
  filter = {
    name       = each.value
    is_deleted = local.sso_tunnel_is_deleted
  }
}

resource "cloudflare_dns_record" "sso_host_pve" {
  provider = cloudflare.dns
  for_each = local.sso_host_tunnel_members

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = each.value.hostname
  type    = local.sso_dns_record_type
  content = lookup(local.sso_host_tunnel_targets, each.value.site, local.sso_lookup_default)
  ttl     = local.sso_dns_ttl
  proxied = local.sso_dns_proxied
}
