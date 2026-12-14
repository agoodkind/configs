# This file defines a scoped Cloudflare WARP Connector account token, Cloudflare Mesh connectors, Warp Login App policies, and an Include mode device profile that cross-region clusters use to join Cloudflare Mesh.

locals {
  cloudflare_zero_trust_team_domain = "goodkind-io.cloudflareaccess.com"
  warp_connector_token_name         = "opentofu-warp-connector"

  mesh_nodes = [
    "terrakube",
  ]

  warp_connector_permission_groups = {
    write = "5b5c774a5d174ca88d046c8889648b3f"
    read  = "1cd960c063a0448481343372c963d8c7"
  }

  warp_login_policy_ids = {
    goodkind_io_gworkspace = "79192a28-9a53-4659-8a53-6561d13c1426"
    bedeir_com_emails      = "6cb3c945-dc19-4900-b55c-4c2e72cdbf03"
  }

  mesh_include = [
    { address = "100.96.0.0/12", description = "Cloudflare Mesh addresses" },
    { address = "3d06:bad:b01:200::/56", description = "Suburban IPv6" },
    { address = "10.240.0.0/16", description = "Suburban IPv4" },
  ]
}

resource "cloudflare_account_token" "warp_connector" {
  provider = cloudflare.token_minter

  account_id = module.contracts.cloudflare_account_id
  name       = local.warp_connector_token_name

  policies = [{
    effect = "allow"
    permission_groups = [
      { id = local.warp_connector_permission_groups.write },
      { id = local.warp_connector_permission_groups.read },
    ]
    resources = jsonencode({
      "com.cloudflare.api.account.${module.contracts.cloudflare_account_id}" = "*"
    })
  }]
}

resource "cloudflare_zero_trust_tunnel_warp_connector" "mesh" {
  provider = cloudflare.warp_connector
  for_each = toset(local.mesh_nodes)

  account_id = module.contracts.cloudflare_account_id
  name       = each.key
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
  ]
}

resource "cloudflare_zero_trust_device_custom_profile" "cloudflare_mesh" {
  provider = cloudflare.zero_trust

  account_id  = module.contracts.cloudflare_account_id
  name        = "cloudflare-mesh"
  description = "Route cross-region subnets through Cloudflare Mesh"
  match       = format("identity.email == %q", "warp_connector@${local.cloudflare_zero_trust_team_domain}")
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
  include             = local.mesh_include
}
