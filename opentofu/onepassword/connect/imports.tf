# This file imports existing Cloudflare Tunnel and ingress configuration into onepassword/connect state during migration from shared/cloudflare-zero-trust.

import {
  to = cloudflare_zero_trust_tunnel_cloudflared.connect
  id = "ee7d7ca7d611ef8c2a07885e8362de0c/7037159c-25bf-4747-9faa-a431454fa999"
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared_config.connect
  id = "ee7d7ca7d611ef8c2a07885e8362de0c/7037159c-25bf-4747-9faa-a431454fa999"
}
