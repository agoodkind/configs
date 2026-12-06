locals {
  inventory = yamldecode(file("${path.module}/../../inventory.yaml"))
}

resource "cloudflare_dns_record" "inventory_host" {
  provider = cloudflare.dns
  for_each = {
    A    = local.inventory.host.management_ipv4_cidr
    AAAA = local.inventory.host.management_ipv6_cidr
  }

  zone_id = local.cloudflare_zone_ids[local.inventory.domain]
  name    = join(".", [local.inventory.host.endpoint, local.inventory.host.name, local.inventory.host.network, local.inventory.site, local.inventory.domain])
  type    = each.key
  content = split("/", each.value)[0]
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "inventory_guests" {
  provider = cloudflare.dns
  for_each = merge(concat(values(local.inventory.containers), values(local.inventory.vms))...)

  zone_id = local.cloudflare_zone_ids[local.inventory.domain]
  name    = join(".", [each.key, local.inventory.host.guest_network, local.inventory.site, local.inventory.domain])
  type    = "AAAA"
  content = split("/", each.value.ipv6_cidr)[0]
  ttl     = 1
  proxied = false
}
