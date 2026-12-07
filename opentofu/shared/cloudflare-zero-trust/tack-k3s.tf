# This file defines Tack K3s Cloudflare Tunnel, ingress rules, and cloudflared connectors that shared/cloudflare-zero-trust uses to route public HTTPS requests to Tack.

module "tack_application" {
  source = "../../modules/configuration/tack/application"
}

module "artifacts" {
  source = "../../modules/configuration/artifacts"
}

locals {
  vp6670 = module.contracts.hosts.vp6670

  tack_connectors = {
    prod = {
      connector_count = 2
      guest = merge(local.vp6670.guests.tack-k3s-1, {
        service_key = local.vp6670.guests.tack-k3s-1.name
        dns_servers = local.vp6670.host.dns_servers
      })
      token_version = 1
      hypervisor = {
        address      = local.vp6670.host.management_fqdn
        api_endpoint = local.vp6670.host.api_endpoint
        node_name    = local.vp6670.host.name
      }
    }
  }

  tack_application_identities = {
    prod = module.tack_application.identity
  }

  tack_hostnames = concat(
    ["tack.${module.contracts.root_domain}", "tack.home.${module.contracts.root_domain}"],
    sort(keys(module.contracts.tack_domain_aliases)),
  )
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
    ingress = concat([
      for hostname in local.tack_hostnames : {
        hostname       = hostname
        service        = local.tack_application_identities.prod.origin
        origin_request = { http_host_header = "tack.home.${module.contracts.root_domain}" }
      }
    ], [{ service = "http_status:404" }])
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
  namespace        = local.tack_application_identities[each.key].namespace
  connector_prefix = local.tack_application_identities[each.key].connector_prefix
  manifest_prefix  = local.tack_application_identities[each.key].connector_manifest_prefix
  revision_label   = local.tack_application_identities[each.key].revision_label
  image            = module.artifacts.cloudflared_image

  depends_on = [cloudflare_zero_trust_tunnel_cloudflared_config.tack_k3s]
}
