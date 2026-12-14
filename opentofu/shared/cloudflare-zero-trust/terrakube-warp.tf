# This file defines Cloudflare Zero Trust WARP enrollment resources and an Include mode device profile that Terrakube VM 126 uses to route traffic to Suburban subnets.

locals {
  cloudflare_zero_trust_team_domain = "goodkind-io.cloudflareaccess.com"

  warp_login_policy_ids = {
    goodkind_io_gworkspace = "79192a28-9a53-4659-8a53-6561d13c1426"
    bedeir_com_emails      = "6cb3c945-dc19-4900-b55c-4c2e72cdbf03"
  }

  terrakube_warp_include = [
    { address = "3d06:bad:b01:200::/56", description = "Suburban IPv6" },
    { address = "10.240.0.0/16", description = "Suburban IPv4" },
  ]
}

resource "cloudflare_zero_trust_access_service_token" "terrakube_warp" {
  provider = cloudflare.zero_trust

  account_id = module.contracts.cloudflare_account_id
  name       = "terrakube-warp"
  duration   = "forever"
}

resource "cloudflare_zero_trust_access_policy" "terrakube_warp_enrollment" {
  provider = cloudflare.zero_trust

  account_id = module.contracts.cloudflare_account_id
  name       = "terrakube-warp-enrollment"
  decision   = "non_identity"

  include = [{
    service_token = {
      token_id = cloudflare_zero_trust_access_service_token.terrakube_warp.id
    }
  }]
}

resource "cloudflare_zero_trust_access_application" "warp_login" {
  provider = cloudflare.zero_trust

  account_id                = module.contracts.cloudflare_account_id
  name                      = "Warp Login App"
  type                      = "warp"
  domain                    = "${local.cloudflare_zero_trust_team_domain}/warp"
  session_duration          = "24h"
  auto_redirect_to_identity = false

  policies = [
    {
      id         = local.warp_login_policy_ids.goodkind_io_gworkspace
      precedence = 1
    },
    {
      id         = local.warp_login_policy_ids.bedeir_com_emails
      precedence = 2
    },
    {
      id         = cloudflare_zero_trust_access_policy.terrakube_warp_enrollment.id
      precedence = 3
    },
  ]
}

resource "cloudflare_zero_trust_device_custom_profile" "terrakube_headless" {
  provider = cloudflare.zero_trust

  account_id  = module.contracts.cloudflare_account_id
  name        = "terrakube-headless"
  description = "Route Suburban subnets through WARP for Terrakube"
  match       = format("identity.email == %q", "non_identity@${local.cloudflare_zero_trust_team_domain}")
  precedence  = 497

  enabled                        = true
  allow_mode_switch              = false
  allow_updates                  = false
  allowed_to_leave               = false
  auto_connect                   = 0
  captive_portal                 = 180
  disable_auto_fallback          = false
  exclude_office_ips             = false
  lan_allow_minutes              = 0
  register_interface_ip_with_dns = false
  switch_locked                  = true
  tunnel_protocol                = "masque"

  service_mode_v2 = {
    mode = "warp"
  }

  dns_search_suffixes = []
  include             = local.terrakube_warp_include
}
