# This file defines Cloudflare DNS records for Proxmox management endpoints and guest hostnames.

resource "cloudflare_dns_record" "vp6670_management" {
  provider = cloudflare.dns
  for_each = {
    A    = module.contracts.hosts.vp6670.host.management_ipv4
    AAAA = module.contracts.hosts.vp6670.host.management_ipv6
  }

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = module.contracts.hosts.vp6670.host.management_fqdn
  type    = each.key
  content = each.value
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "vp6670_guest" {
  provider = cloudflare.dns
  for_each = module.contracts.hosts.vp6670.guests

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
    A    = module.contracts.hosts.p8z68.host.management_ipv4
    AAAA = module.contracts.hosts.p8z68.host.management_ipv6
  }

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = module.contracts.hosts.p8z68.host.management_fqdn
  type    = each.key
  content = each.value
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "p8z68_guest" {
  provider = cloudflare.dns
  for_each = module.contracts.hosts.p8z68.guests

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = each.value.hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}
