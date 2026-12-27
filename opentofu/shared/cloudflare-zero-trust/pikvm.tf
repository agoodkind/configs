# This file defines Cloudflare Tunnel, private route, and Access application that operators use to open suburban PiKVM web console and SSH.

locals {
  pikvm_hostname        = "pikvm.management.suburban.${module.contracts.root_domain}"
  pikvm_legacy_hostname = "suburban-pikvm.${module.contracts.root_domain}"
  pikvm_origin          = "https://localhost:443"

  # PiKVM must assign these addresses to its loopback interface through systemd-networkd. OpenTofu does not manage PiKVM itself.
  pikvm_route      = "10.240.0.2/32"
  pikvm_ipv6_route = "3d06:bad:b01:200::2/128"
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "pikvm" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  name       = "suburban-pikvm"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "pikvm" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.pikvm.id
  source     = "cloudflare"
  config = {
    # PiKVM serves its web console with a self-signed certificate.
    ingress = [
      {
        hostname       = local.pikvm_hostname
        service        = local.pikvm_origin
        origin_request = { no_tls_verify = true }
      },
      {
        hostname       = local.pikvm_legacy_hostname
        service        = local.pikvm_origin
        origin_request = { no_tls_verify = true }
      },
      {
        service = "http_status:404"
      },
    ]
    warp_routing = { enabled = true }
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_route" "pikvm" {
  provider = cloudflare.tunnel_routes

  account_id         = module.contracts.cloudflare_account_id
  network            = local.pikvm_route
  tunnel_id          = cloudflare_zero_trust_tunnel_cloudflared.pikvm.id
  virtual_network_id = "8a034fb6-d06e-4c08-a567-7860e351635e"
  comment            = "pikvm"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_route" "pikvm_ipv6" {
  provider = cloudflare.tunnel_routes

  account_id         = module.contracts.cloudflare_account_id
  network            = local.pikvm_ipv6_route
  tunnel_id          = cloudflare_zero_trust_tunnel_cloudflared.pikvm.id
  virtual_network_id = "8a034fb6-d06e-4c08-a567-7860e351635e"
  comment            = "pikvm"
}

resource "cloudflare_zero_trust_access_application" "pikvm" {
  provider = cloudflare.zero_trust

  account_id                 = module.contracts.cloudflare_account_id
  name                       = "PiKVM suburban"
  type                       = "self_hosted"
  domain                     = local.pikvm_hostname
  session_duration           = "24h"
  app_launcher_visible       = true
  auto_redirect_to_identity  = false
  enable_binding_cookie      = false
  http_only_cookie_attribute = true
  options_preflight_bypass   = false

  destinations = [
    {
      type = "public"
      uri  = local.pikvm_hostname
    },
    {
      type = "public"
      uri  = local.pikvm_legacy_hostname
    },
  ]

  policies = [{
    id         = local.warp_login_policy_ids.goodkind_io_gworkspace
    precedence = 1
  }]
}
