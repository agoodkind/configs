# This file defines a Cloudflare Tunnel and ingress rules that shared/cloudflare-zero-trust uses to route public HTTPS requests to Terrakube.

locals {
  terrakube_domain = "tf.infra.${module.contracts.root_domain}"
}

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
    ingress = [
      {
        hostname       = "dashboard.${local.terrakube_domain}"
        service        = "http://terrakube-proxy.terrakube.svc.cluster.local.:8080"
        origin_request = { http_host_header = "dashboard.${local.terrakube_domain}" }
      },
      {
        hostname       = "hooks.${local.terrakube_domain}"
        service        = "http://terrakube-proxy.terrakube.svc.cluster.local.:8081"
        origin_request = { http_host_header = "hooks.${local.terrakube_domain}" }
      },
      {
        service = "http_status:404"
      },
    ]
    warp_routing = { enabled = false }
  }
}
