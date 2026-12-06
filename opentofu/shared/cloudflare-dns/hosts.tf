module "vp6670" {
  source = "../../hosts/vp6670"
}

resource "cloudflare_dns_record" "vp6670_management" {
  provider = cloudflare.dns
  for_each = {
    A    = module.vp6670.host.management_ipv4
    AAAA = module.vp6670.host.management_ipv6
  }

  zone_id = local.cloudflare_zone_ids["goodkind.io"]
  name    = module.vp6670.host.management_fqdn
  type    = each.key
  content = each.value
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "vp6670_guest" {
  provider = cloudflare.dns
  for_each = module.vp6670.guests

  zone_id = local.cloudflare_zone_ids["goodkind.io"]
  name    = each.value.hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "vp6670_pool" {
  provider = cloudflare.dns
  for_each = module.vp6670.pool_records

  zone_id = local.cloudflare_zone_ids["goodkind.io"]
  name    = each.value.hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}
