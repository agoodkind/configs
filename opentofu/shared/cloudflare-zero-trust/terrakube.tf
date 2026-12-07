# This file defines a Cloudflare Tunnel and cloudflared connector that shared/cloudflare-zero-trust uses to route public HTTPS requests to Terrakube.

locals {
  terrakube_connectors = module.configuration.terrakube_connectors
  terrakube_domain     = "tf.infra.goodkind.io"
  terrakube_ingress = [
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
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "terrakube" {
  provider = cloudflare.tunnels
  for_each = local.terrakube_connectors

  account_id = module.contracts.cloudflare_account_id
  name       = module.contracts.terrakube_tunnel_names[each.key]
  config_src = "cloudflare"

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "terrakube" {
  provider = cloudflare.tunnels
  for_each = local.terrakube_connectors

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.terrakube[each.key].id
  source     = "cloudflare"
  config = {
    ingress      = local.terrakube_ingress
    warp_routing = { enabled = false }
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "terrakube" {
  provider = cloudflare.tunnels
  for_each = local.terrakube_connectors

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.terrakube[each.key].id
}

module "terrakube_cloudflared" {
  source   = "../../modules/platform/cloudflared"
  for_each = local.terrakube_connectors

  guest            = each.value.guest
  tunnel_id        = cloudflare_zero_trust_tunnel_cloudflared.terrakube[each.key].id
  token            = data.cloudflare_zero_trust_tunnel_cloudflared_token.terrakube[each.key].token
  token_version    = each.value.token_version
  connector_count  = each.value.connector_count
  namespace        = "terrakube"
  connector_prefix = "cloudflared"
  manifest_prefix  = "terrakube-cloudflared"
  revision_label   = "terrakube-revision"
  image            = module.configuration.cloudflared_image

  depends_on = [cloudflare_zero_trust_tunnel_cloudflared_config.terrakube]
}
