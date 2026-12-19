# This file detaches 1Password Connect tunnel resources from shared/cloudflare-zero-trust state without destroying live Cloudflare tunnels.

removed {
  from = cloudflare_zero_trust_tunnel_cloudflared.onepassword_connect

  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_zero_trust_tunnel_cloudflared_config.onepassword_connect

  lifecycle {
    destroy = false
  }
}
