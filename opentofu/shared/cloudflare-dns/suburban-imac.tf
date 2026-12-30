# This file defines management DNS records that shared/cloudflare-dns publishes for Suburban iMac SSH and Apple Remote Desktop access over WARP.

locals {
  suburban_imac_ipv4_host = 3
  suburban_imac_ipv6_host = "3"
  suburban_imac_hostname  = "imac.${module.suburban.networks.management.domain}"
  suburban_imac_records = {
    A    = local.suburban_imac_ipv4
    AAAA = local.suburban_imac_ipv6
  }
  suburban_imac_ttl     = 1
  suburban_imac_proxied = false
}

resource "cloudflare_dns_record" "suburban_imac_management" {
  provider = cloudflare.dns
  for_each = local.suburban_imac_records

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.suburban_imac_hostname
  type    = each.key
  content = each.value
  ttl     = local.suburban_imac_ttl
  proxied = local.suburban_imac_proxied
}
