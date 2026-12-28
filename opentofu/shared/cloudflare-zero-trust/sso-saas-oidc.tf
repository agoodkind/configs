# This file defines generic Cloudflare Access for SaaS OIDC applications and OpenBao write-only secret exports discovered from colocated cloudflare-sso.yaml manifests.

locals {
  sso_manifest_root_relative = "../.."
  sso_manifest_glob          = "*/**/cloudflare-sso.yaml"
  sso_path_join_format       = "%s/%s"
  sso_empty_map              = {}
  sso_oidc_key               = "oidc"
  sso_self_hosted_key        = "self_hosted"
  sso_self_hosted_bypass_key = "self_hosted_bypass"
  sso_aud_exports_key        = "aud_exports"
  sso_aud_export_field       = "aud_export"
  sso_host_tunnel_key        = "host_tunnel"
  sso_ssh_target_key         = "ssh_target"

  saas_app_type              = "saas"
  saas_auth_type             = "oidc"
  saas_session_duration      = "24h"
  saas_access_token_lifetime = "1h"
  saas_policy_precedence     = 1
  saas_scopes                = ["openid", "email", "profile", "groups"]
  saas_app_launcher_visible  = false
  saas_auto_redirect         = true
  saas_oidc_issuer_format    = "https://%s/cdn-cgi/access/sso/oidc/%s"
  saas_secret_version        = 2
  saas_lookup_default        = null

  saas_grant_profiles = {
    confidential = {
      grant_types                      = ["authorization_code"]
      allow_pkce_without_client_secret = false
    }
    pkce = {
      grant_types                      = ["authorization_code_with_pkce"]
      allow_pkce_without_client_secret = true
    }
  }
}

resource "cloudflare_zero_trust_access_application" "oidc_saas" {
  provider = cloudflare.zero_trust
  for_each = local.oidc_saas_apps

  account_id                = module.contracts.cloudflare_account_id
  name                      = each.value.name
  type                      = local.saas_app_type
  session_duration          = local.saas_session_duration
  app_launcher_visible      = local.saas_app_launcher_visible
  auto_redirect_to_identity = local.saas_auto_redirect
  allowed_idps              = [cloudflare_zero_trust_access_identity_provider.google_workspace.id]

  saas_app = {
    auth_type                        = local.saas_auth_type
    access_token_lifetime            = local.saas_access_token_lifetime
    grant_types                      = each.value.grant_types
    allow_pkce_without_client_secret = each.value.allow_pkce_without_client_secret
    redirect_uris                    = each.value.redirect_uris
    scopes                           = local.saas_scopes
  }

  policies = [{
    id         = cloudflare_zero_trust_access_policy.infra_admins.id
    precedence = local.saas_policy_precedence
  }]
}

resource "vault_kv_secret_v2" "oidc_saas_client" {
  for_each = local.oidc_saas_apps

  mount                = local.secrets_kv_mount
  name                 = each.value.secret_path
  data_json_wo         = lookup(local.oidc_saas_secret_payloads, each.key, local.saas_lookup_default)
  data_json_wo_version = local.saas_secret_version
}
