# This file defines generic site Cloudflare Tunnels, tunnel token exports, Infrastructure SSH targets, and SSH Access policy discovered from colocated cloudflare-sso.yaml manifests.

locals {
  host_tunnel_config_src       = "cloudflare"
  host_tunnel_fallback_service = "http_status:404"
  host_tunnel_no_tls_verify    = true
  host_tunnel_warp_routing     = true
  host_tunnel_token_version    = 1
  ssh_virtual_network_id       = "8a034fb6-d06e-4c08-a567-7860e351635e"
  ssh_app_name                 = "Proxmox SSH"
  ssh_app_type                 = "infrastructure"
  ssh_policy_name              = "Infra Admins SSH"
  ssh_policy_decision          = "allow"
  ssh_policy_precedence        = 1
  ssh_port                     = 22
  ssh_protocol                 = "SSH"
  ssh_usernames                = ["root"]
  ssh_allow_email_alias        = false
  host_lookup_default          = null
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "site_hosts" {
  provider = cloudflare.tunnels
  for_each = local.host_tunnel_names

  account_id = module.contracts.cloudflare_account_id
  name       = each.value
  config_src = local.host_tunnel_config_src
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "site_hosts" {
  provider = cloudflare.tunnels
  for_each = local.host_tunnel_names

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = lookup(local.site_host_tunnel_ids, each.key, local.host_lookup_default)
  source     = local.host_tunnel_config_src

  config = {
    ingress      = lookup(local.site_host_tunnel_ingress, each.key, local.host_lookup_default)
    warp_routing = { enabled = local.host_tunnel_warp_routing }
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "site_hosts" {
  provider = cloudflare.tunnels
  for_each = local.host_tunnel_names

  account_id = module.contracts.cloudflare_account_id
  tunnel_id  = lookup(local.site_host_tunnel_ids, each.key, local.host_lookup_default)
}

resource "vault_kv_secret_v2" "host_cloudflared_token" {
  for_each = local.host_tunnel_members

  mount                = local.secrets_kv_mount
  name                 = each.value.token_secret_path
  data_json_wo         = lookup(local.host_tunnel_token_payloads, each.key, local.host_lookup_default)
  data_json_wo_version = local.host_tunnel_token_version
}

resource "cloudflare_zero_trust_access_infrastructure_target" "proxmox" {
  provider = cloudflare.zero_trust
  for_each = local.ssh_targets

  account_id = module.contracts.cloudflare_account_id
  hostname   = each.value.hostname

  ip = {
    ipv4 = {
      ip_addr            = each.value.ipv4
      virtual_network_id = local.ssh_virtual_network_id
    }
    ipv6 = {
      ip_addr            = each.value.ipv6
      virtual_network_id = local.ssh_virtual_network_id
    }
  }

  tags = {
    role = each.value.role
  }
}

resource "cloudflare_zero_trust_access_application" "proxmox_ssh" {
  provider = cloudflare.zero_trust

  account_id   = module.contracts.cloudflare_account_id
  name         = local.ssh_app_name
  type         = local.ssh_app_type
  allowed_idps = [cloudflare_zero_trust_access_identity_provider.google_workspace.id]

  target_criteria = [
    {
      port     = local.ssh_port
      protocol = local.ssh_protocol
      target_attributes = {
        hostname = local.ssh_target_hostnames
      }
    },
  ]

  policies = [
    {
      name       = local.ssh_policy_name
      decision   = local.ssh_policy_decision
      precedence = local.ssh_policy_precedence

      include = [
        {
          gsuite = {
            email                = module.sso_contracts.admin_group
            identity_provider_id = cloudflare_zero_trust_access_identity_provider.google_workspace.id
          }
        },
      ]

      connection_rules = {
        ssh = {
          usernames         = local.ssh_usernames
          allow_email_alias = local.ssh_allow_email_alias
        }
      }
    },
  ]
}
