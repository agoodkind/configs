# This file defines cloudflared connector settings that onepassword/connect uses to publish Connect through Cloudflare Tunnel.

locals {
  cloudflared_image            = "docker.io/cloudflare/cloudflared:2026.12.1@sha256:f982e967f083fdb1c6da08954f21e839e117c269f914ec84bfb364f944788cc7"
  cloudflared_token_version    = 1
  cloudflared_connector_count  = 1
  cloudflared_connector_prefix = "cloudflared"
  cloudflared_manifest_prefix  = "onepassword-connect-cloudflared"
  cloudflared_revision_label   = "onepassword-connect-revision"
}
