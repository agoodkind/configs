locals {
  vp6670 = yamldecode(file("${path.root}/../../hosts/vp6670.yaml"))
}

resource "cloudflare_dns_record" "vp6670_management" {
  provider = cloudflare.dns
  for_each = {
    A    = local.vp6670.host.management_ipv4
    AAAA = local.vp6670.host.management_ipv6
  }

  zone_id = local.cloudflare_zone_ids["goodkind.io"]
  name    = "pve.${local.vp6670.host.name}.management.${local.vp6670.host.site}.goodkind.io"
  type    = each.key
  content = each.value
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "vp6670_guest" {
  provider = cloudflare.dns
  for_each = local.vp6670.guests

  zone_id = local.cloudflare_zone_ids["goodkind.io"]
  name    = "${each.key}.vmnet.${local.vp6670.host.site}.goodkind.io"
  type    = "AAAA"
  content = "${local.vp6670.host.guest_prefix}${each.value.vmid}"
  ttl     = 1
  proxied = false
}
