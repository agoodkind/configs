# This file defines a Cloudflare Tunnel and ingress rules that shared/cloudflare-zero-trust uses to route public HTTPS requests to Terrakube.

resource "cloudflare_zero_trust_tunnel_cloudflared" "terrakube" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  name       = module.contracts.terrakube_tunnel_names.prod
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "terrakube" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.terrakube.id
  source     = "cloudflare"
  config = {
    ingress      = local.terrakube_ingress
    warp_routing = { enabled = false }
  }
}
