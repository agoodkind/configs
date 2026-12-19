# This file drops Terrakube Cloudflare Tunnel and ingress configuration from shared/cloudflare-zero-trust state without destroying them while ownership transfers to terrakube/service.

removed {
  from = cloudflare_zero_trust_tunnel_cloudflared.terrakube

  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_zero_trust_tunnel_cloudflared_config.terrakube

  lifecycle {
    destroy = false
  }
}
