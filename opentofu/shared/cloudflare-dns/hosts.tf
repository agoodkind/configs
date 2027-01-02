# This file defines Cloudflare DNS records for Proxmox management endpoints, Dell iDRAC interfaces, and guest hostnames.

resource "cloudflare_dns_record" "vp6670_management" {
  provider = cloudflare.dns
  for_each = {
    A    = module.vp6670_host.management_ipv4
    AAAA = module.vp6670_host.management_ipv6
  }

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = module.vp6670_host.management_fqdn
  type    = each.key
  content = each.value
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "vp6670_guest" {
  provider = cloudflare.dns
  for_each = local.vp6670_guests

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = each.value.hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "p8z68_management" {
  provider = cloudflare.dns
  for_each = {
    A    = module.p8z68.host.management_ipv4
    AAAA = module.p8z68.host.management_ipv6
  }

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = module.p8z68.host.management_fqdn
  type    = each.key
  content = each.value
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "p8z68_guest" {
  provider = cloudflare.dns
  for_each = module.p8z68.guests

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = each.value.hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "xr11_management" {
  provider = cloudflare.dns
  for_each = {
    A    = module.xr11_host.management_ipv4
    AAAA = module.xr11_host.management_ipv6
  }

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = module.xr11_host.management_fqdn
  type    = each.key
  content = each.value
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "xr11_idrac" {
  provider = cloudflare.dns
  zone_id  = module.contracts.cloudflare_zones.goodkind_io.id
  name     = module.xr11_host.idrac_fqdn
  type     = "AAAA"
  content  = module.xr11_host.idrac_ipv6
  ttl      = 1
  proxied  = false
}

resource "cloudflare_dns_record" "r640_management" {
  provider = cloudflare.dns
  for_each = {
    A    = module.r640_host.management_ipv4
    AAAA = module.r640_host.management_ipv6
  }

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = module.r640_host.management_fqdn
  type    = each.key
  content = each.value
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "r640_idrac" {
  provider = cloudflare.dns
  zone_id  = module.contracts.cloudflare_zones.goodkind_io.id
  name     = module.r640_host.idrac_fqdn
  type     = "AAAA"
  content  = module.r640_host.idrac_ipv6
  ttl      = 1
  proxied  = false
}

resource "cloudflare_dns_record" "r640_guest" {
  provider = cloudflare.dns
  for_each = module.r640.guests

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = each.value.hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}
