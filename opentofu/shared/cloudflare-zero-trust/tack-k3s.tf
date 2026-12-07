# This file defines Tack K3s Cloudflare Tunnel, ingress rules, and cloudflared connectors that shared/cloudflare-zero-trust uses to route public HTTPS requests to Tack.

module "tack_application" {
  source = "../../modules/configuration/tack/application"
}

module "artifacts" {
  source = "../../modules/configuration/artifacts"
}

locals {
  tack_identity        = module.tack_application.identity
  tack_origin          = local.tack_identity.origin
  tack_public_hostname = "tack.${module.contracts.root_domain}"
  tack_home_hostname   = "tack.home.${module.contracts.root_domain}"

  tack_primary_ingress = [
    {
      hostname       = local.tack_public_hostname
      service        = local.tack_origin
      origin_request = { http_host_header = local.tack_home_hostname }
    },
    {
      hostname       = local.tack_home_hostname
      service        = local.tack_origin
      origin_request = { http_host_header = local.tack_home_hostname }
    },
  ]

  tack_alias_ingress = [
    for hostname in sort(keys(module.contracts.tack_domain_aliases)) : {
      hostname       = hostname
      service        = local.tack_origin
      origin_request = { http_host_header = local.tack_home_hostname }
    }
  ]

  tack_ingress = concat(
    local.tack_primary_ingress,
    local.tack_alias_ingress,
    [{ service = "http_status:404" }],
  )

  tack_connectors = {
    prod = {
      connector_count = 2
      token_version   = 1
      guest = {
        node        = module.contracts.hosts.vp6670.guests.tack-k3s-1.node
        vmid        = module.contracts.hosts.vp6670.guests.tack-k3s-1.vmid
        dns_servers = module.contracts.hosts.vp6670.host.dns_servers
      }
      hypervisor = {
        api_endpoint = module.contracts.hosts.vp6670.host.api_endpoint
        node_name    = module.contracts.hosts.vp6670.host.name
      }
    }
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "tack_k3s" {
  provider = cloudflare.tunnels
  for_each = local.tack_connectors

  account_id = module.contracts.cloudflare_account_id
  name       = module.contracts.tack_k3s_tunnel_names[each.key]
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "tack_k3s" {
  provider = cloudflare.tunnels
  for_each = local.tack_connectors

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.tack_k3s[each.key].id
  source     = "cloudflare"
  config = {
    ingress      = local.tack_ingress
    warp_routing = { enabled = true }
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "tack_k3s" {
  provider = cloudflare.tunnels
  for_each = local.tack_connectors

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.tack_k3s[each.key].id
}

module "tack_cloudflared" {
  source   = "../../modules/platform/cloudflared"
  for_each = local.tack_connectors

  guest            = each.value.guest
  tunnel_id        = cloudflare_zero_trust_tunnel_cloudflared.tack_k3s[each.key].id
  token            = data.cloudflare_zero_trust_tunnel_cloudflared_token.tack_k3s[each.key].token
  token_version    = each.value.token_version
  connector_count  = each.value.connector_count
  namespace        = local.tack_identity.namespace
  connector_prefix = local.tack_identity.connector_prefix
  manifest_prefix  = local.tack_identity.connector_manifest_prefix
  revision_label   = local.tack_identity.revision_label
  image            = module.artifacts.cloudflared_image

  depends_on = [cloudflare_zero_trust_tunnel_cloudflared_config.tack_k3s]
}
