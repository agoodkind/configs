# This file defines default virtual network Cloudflare Tunnel routes that WARP clients use to reach Suburban management and guest networks through suburban-hosts.

locals {
  suburban_default_vnet_id     = "8a034fb6-d06e-4c08-a567-7860e351635e"
  suburban_default_site        = "suburban"
  suburban_default_route_label = "Suburban default route via suburban-hosts"
  ipv4_host_route_format       = "%s/32"
  ipv6_host_route_format       = "%s::%s/128"
  suburban_p8z68_ipv4_host     = 1
  suburban_p8z68_ipv6_host     = "1"

  suburban_default_routes = {
    p8z68_ipv4  = local.suburban_p8z68_ipv4_route
    p8z68_ipv6  = local.suburban_p8z68_ipv6_route
    guests_ipv4 = module.suburban_addressing.networks.vmnet.ipv4_cidr
    guests_ipv6 = module.suburban_addressing.networks.vmnet.cidr
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_route" "suburban_default" {
  provider = cloudflare.tunnel_routes
  for_each = local.suburban_default_routes

  account_id         = module.contracts.cloudflare_account_id
  network            = each.value
  tunnel_id          = lookup(local.site_host_tunnel_ids, local.suburban_default_site, local.host_lookup_default)
  virtual_network_id = local.suburban_default_vnet_id
  comment            = local.suburban_default_route_label
}
