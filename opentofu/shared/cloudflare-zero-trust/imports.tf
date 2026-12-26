# This file defines one-time state imports that shared/cloudflare-zero-trust uses to adopt existing suburban PiKVM resources, Access organization settings, and App Launcher.

import {
  to = cloudflare_zero_trust_tunnel_cloudflared.pikvm
  id = "ee7d7ca7d611ef8c2a07885e8362de0c/6e73b6d4-2e0a-4a0c-b72f-b8b70d20f909"
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared_config.pikvm
  id = "ee7d7ca7d611ef8c2a07885e8362de0c/6e73b6d4-2e0a-4a0c-b72f-b8b70d20f909"
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared_route.pikvm
  id = "ee7d7ca7d611ef8c2a07885e8362de0c/867d2b06-7dc2-4370-a4b8-79061203a1af"
}

import {
  to = cloudflare_zero_trust_access_application.pikvm
  id = "accounts/ee7d7ca7d611ef8c2a07885e8362de0c/2e41d11a-e6cb-41c8-9908-977befdb06a5"
}

import {
  to = cloudflare_zero_trust_organization.goodkind_io
  id = "ee7d7ca7d611ef8c2a07885e8362de0c"
}

import {
  to = cloudflare_zero_trust_access_application.app_launcher
  id = "accounts/ee7d7ca7d611ef8c2a07885e8362de0c/152d180d-7264-48c3-98d4-06501327bd5e"
}
