# This file defines a cloudflared connector that terrakube/service uses to connect Terrakube to Cloudflare.

locals {
  cloudflared_guest = {
    node        = local.terrakube.node
    vmid        = local.terrakube.vmid
    dns_servers = local.host.dns_servers
  }
  cloudflared_token_version   = 1
  cloudflared_connector_count = 1
  cloudflared_prefix          = "cloudflared"
  cloudflared_manifest_prefix = "terrakube-cloudflared"
  cloudflared_revision_label  = "terrakube-revision"
}
