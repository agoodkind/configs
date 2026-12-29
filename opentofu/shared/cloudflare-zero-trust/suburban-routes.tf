# This file defines default virtual network Cloudflare Tunnel routes that WARP clients use to reach Suburban management and guest networks through suburban-hosts.

locals {
  suburban_default_vnet_id     = "8a034fb6-d06e-4c08-a567-7860e351635e"
  suburban_default_site        = "suburban"
  suburban_default_route_label = "Suburban default route via suburban-hosts"

  suburban_default_routes = {
    p8z68_ipv4  = "10.240.0.1/32"
    p8z68_ipv6  = "3d06:bad:b01:200::1/128"
    guests_ipv4 = "10.240.1.0/24"
    guests_ipv6 = "3d06:bad:b01:201::/64"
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
