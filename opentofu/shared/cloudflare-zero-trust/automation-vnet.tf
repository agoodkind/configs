# This file defines a dedicated automation Cloudflare virtual network and Suburban CIDR routes that Terrakube cloudflare-mesh uses to connect to p8z68 on port 22 without Infrastructure SSH interception.

locals {
  automation_vnet_name       = "automation"
  automation_vnet_comment    = "Dedicated virtual network for Terrakube cloudflare-mesh automation without Cloudflare Infrastructure SSH targets."
  automation_vnet_is_default = false
  automation_suburban_site   = "suburban"
  automation_route_comment   = "Suburban automation route via suburban-hosts"

  automation_suburban_routes = {
    ipv4 = local.suburban_ipv4_block
    ipv6 = local.suburban_ipv6_block
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_virtual_network" "automation" {
  provider = cloudflare.tunnel_routes

  account_id         = module.contracts.cloudflare_account_id
  name               = local.automation_vnet_name
  comment            = local.automation_vnet_comment
  is_default_network = local.automation_vnet_is_default
}

resource "cloudflare_zero_trust_tunnel_cloudflared_route" "automation_suburban" {
  provider = cloudflare.tunnel_routes
  for_each = local.automation_suburban_routes

  account_id         = module.contracts.cloudflare_account_id
  network            = each.value
  tunnel_id          = lookup(local.site_host_tunnel_ids, local.automation_suburban_site, local.host_lookup_default)
  virtual_network_id = cloudflare_zero_trust_tunnel_cloudflared_virtual_network.automation.id
  comment            = local.automation_route_comment
}
