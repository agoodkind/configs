# This file defines a Cloudflare Tunnel, ingress rules, and a Cloudflare Mesh connector that shared/cloudflare-zero-trust uses to route public HTTPS requests to Terrakube and connect Terrakube to cross-region subnets.

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

locals {
  terrakube_origin_host = "terrakube-proxy.terrakube.svc.cluster.local."
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "terrakube" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  name       = module.terrakube_contracts.tunnel_name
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
        hostname       = module.terrakube_contracts.dashboard_hostname
        service        = "http://${local.terrakube_origin_host}:8080"
        origin_request = { http_host_header = module.terrakube_contracts.dashboard_hostname }
      },
      {
        hostname       = module.terrakube_contracts.hooks_hostname
        service        = "http://${local.terrakube_origin_host}:8081"
        origin_request = { http_host_header = module.terrakube_contracts.hooks_hostname }
      },
      {
        hostname       = module.terrakube_contracts.api_hostname
        service        = "http://${local.terrakube_origin_host}:8082"
        origin_request = { http_host_header = module.terrakube_contracts.api_hostname }
      },
      {
        hostname       = module.terrakube_contracts.registry_hostname
        service        = "http://${local.terrakube_origin_host}:8083"
        origin_request = { http_host_header = module.terrakube_contracts.registry_hostname }
      },
      {
        service = "http_status:404"
      },
    ]
    warp_routing = { enabled = false }
  }
}

resource "cloudflare_zero_trust_tunnel_warp_connector" "terrakube" {
  provider = cloudflare.warp_connector

  account_id = module.contracts.cloudflare_account_id
  name       = "${module.terrakube_contracts.tunnel_name}-mesh"
}
