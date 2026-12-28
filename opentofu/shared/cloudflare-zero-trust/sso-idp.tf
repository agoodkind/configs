# This file defines Google Workspace identity provider, infra-admins group Access policy, and Gateway TCP proxy device settings that shared/cloudflare-zero-trust manages for SSO.

locals {
  google_workspace_oauth_secret_path     = "cloudflare_shared/google-workspace-oauth"
  google_workspace_idp_name              = "Google Workspace"
  google_workspace_idp_type              = "google-apps"
  google_workspace_idp_pkce_enabled      = true
  google_workspace_scim_enabled          = true
  google_workspace_scim_user_deprovision = true
  google_workspace_scim_seat_deprovision = true
  google_workspace_scim_group_deprov     = false
  google_workspace_scim_update_behavior  = "automatic"
  infra_admins_policy_name               = "Infra Admins (Google Workspace)"
  infra_admins_policy_decision           = "allow"
  device_settings_gateway_proxy          = true
  device_settings_gateway_udp_proxy      = true
  device_settings_root_cert_install      = true
  device_settings_use_zt_virtual_ip      = true
  device_settings_disable_for_time       = 86400
}

# cloudflare_zero_trust_access_identity_provider.config.client_secret does not support write-only ephemeral inputs.
data "vault_kv_secret_v2" "google_workspace_oauth" {
  mount = local.secrets_kv_mount
  name  = local.google_workspace_oauth_secret_path
}

resource "cloudflare_zero_trust_access_identity_provider" "google_workspace" {
  provider = cloudflare.zero_trust

  account_id = module.contracts.cloudflare_account_id
  name       = local.google_workspace_idp_name
  type       = local.google_workspace_idp_type

  config = {
    apps_domain   = module.contracts.root_domain
    client_id     = local.google_workspace_oauth_client_id
    client_secret = local.google_workspace_oauth_client_secret
    pkce_enabled  = local.google_workspace_idp_pkce_enabled
  }

  scim_config = {
    enabled                  = local.google_workspace_scim_enabled
    user_deprovision         = local.google_workspace_scim_user_deprovision
    seat_deprovision         = local.google_workspace_scim_seat_deprovision
    group_member_deprovision = local.google_workspace_scim_group_deprov
    identity_update_behavior = local.google_workspace_scim_update_behavior
  }
}

resource "cloudflare_zero_trust_access_policy" "infra_admins" {
  provider = cloudflare.zero_trust

  account_id = module.contracts.cloudflare_account_id
  name       = local.infra_admins_policy_name
  decision   = local.infra_admins_policy_decision

  include = [
    {
      gsuite = {
        email                = module.sso_contracts.admin_group
        identity_provider_id = cloudflare_zero_trust_access_identity_provider.google_workspace.id
      }
    },
  ]
}

resource "cloudflare_zero_trust_device_settings" "goodkind_io" {
  provider = cloudflare.zero_trust

  account_id                            = module.contracts.cloudflare_account_id
  gateway_proxy_enabled                 = local.device_settings_gateway_proxy
  gateway_udp_proxy_enabled             = local.device_settings_gateway_udp_proxy
  root_certificate_installation_enabled = local.device_settings_root_cert_install
  use_zt_virtual_ip                     = local.device_settings_use_zt_virtual_ip
  disable_for_time                      = local.device_settings_disable_for_time
}
