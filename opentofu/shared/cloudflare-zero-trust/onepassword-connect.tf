# This file defines a Cloudflare Tunnel and ingress rules that shared/cloudflare-zero-trust uses to route HTTPS requests to 1Password Connect.

locals {
  connect_origin_host       = "onepassword-connect.onepassword-connect.svc.cluster.local."
  connect_origin_port       = 8080
  connect_origin_url_format = "http://%s:%d"
  connect_config_src        = "cloudflare"
  connect_fallback          = "http_status:404"
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "onepassword_connect" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  name       = module.onepassword_connect_contracts.tunnel_name
  config_src = local.connect_config_src
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "onepassword_connect" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.onepassword_connect.id
  source     = local.connect_config_src
  config = {
    ingress = [
      {
        hostname       = module.onepassword_connect_contracts.hostname
        service        = local.connect_origin_url
        origin_request = { http_host_header = module.onepassword_connect_contracts.hostname }
      },
      {
        service = local.connect_fallback
      },
    ]
    warp_routing = { enabled = false }
  }
}
