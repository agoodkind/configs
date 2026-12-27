# This file defines Cloudflare Tunnel configuration and WARP private routes that operators use for SSH and Apple Remote Desktop access to Suburban iMac.

locals {
  suburban_imac_tunnel_name       = "suburban-imac"
  suburban_imac_tunnel_config_src = "cloudflare"
  suburban_imac_ipv4_route        = "10.240.0.3/32"
  suburban_imac_ipv6_route        = "3d06:bad:b01:200::3/128"
  suburban_imac_virtual_network   = "8a034fb6-d06e-4c08-a567-7860e351635e"
  suburban_imac_route_comment     = "suburban-imac"
  suburban_imac_fallback_service  = "http_status:404"
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "suburban_imac" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  name       = local.suburban_imac_tunnel_name
  config_src = local.suburban_imac_tunnel_config_src
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "suburban_imac" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.suburban_imac.id
  source     = local.suburban_imac_tunnel_config_src
  config = {
    ingress = [
      {
        service = local.suburban_imac_fallback_service
      },
    ]
    warp_routing = { enabled = true }
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_route" "suburban_imac_ipv4" {
  provider = cloudflare.tunnel_routes

  account_id         = module.contracts.cloudflare_account_id
  network            = local.suburban_imac_ipv4_route
  tunnel_id          = cloudflare_zero_trust_tunnel_cloudflared.suburban_imac.id
  virtual_network_id = local.suburban_imac_virtual_network
  comment            = local.suburban_imac_route_comment
}

resource "cloudflare_zero_trust_tunnel_cloudflared_route" "suburban_imac_ipv6" {
  provider = cloudflare.tunnel_routes

  account_id         = module.contracts.cloudflare_account_id
  network            = local.suburban_imac_ipv6_route
  tunnel_id          = cloudflare_zero_trust_tunnel_cloudflared.suburban_imac.id
  virtual_network_id = local.suburban_imac_virtual_network
  comment            = local.suburban_imac_route_comment
}
