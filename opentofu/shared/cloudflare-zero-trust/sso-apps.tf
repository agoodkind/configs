# This file defines generic Cloudflare Access self-hosted applications and Access audience tag exports discovered from colocated cloudflare-sso.yaml manifests.

locals {
  sso_self_hosted_type            = "self_hosted"
  sso_self_hosted_session         = "24h"
  sso_self_hosted_launcher        = true
  sso_self_hosted_bypass_launcher = false
  sso_self_hosted_auto_redirect   = true
  sso_self_hosted_binding         = false
  sso_self_hosted_http_only       = true
  sso_self_hosted_preflight       = false
  sso_self_hosted_dest_type       = "public"
  sso_self_hosted_priority        = 1
  sso_aud_secret_version          = 1
}

resource "cloudflare_zero_trust_access_application" "sso_self_hosted" {
  provider = cloudflare.zero_trust
  for_each = local.sso_self_hosted_apps

  account_id                 = module.contracts.cloudflare_account_id
  name                       = each.value.name
  type                       = local.sso_self_hosted_type
  domain                     = each.value.domain
  session_duration           = local.sso_self_hosted_session
  app_launcher_visible       = local.sso_self_hosted_launcher
  auto_redirect_to_identity  = local.sso_self_hosted_auto_redirect
  enable_binding_cookie      = local.sso_self_hosted_binding
  http_only_cookie_attribute = local.sso_self_hosted_http_only
  options_preflight_bypass   = local.sso_self_hosted_preflight
  allowed_idps               = [cloudflare_zero_trust_access_identity_provider.google_workspace.id]

  destinations = [
    {
      type = local.sso_self_hosted_dest_type
      uri  = each.value.domain
    },
  ]

  policies = [{
    id         = cloudflare_zero_trust_access_policy.infra_admins.id
    precedence = local.sso_self_hosted_priority
  }]
}

resource "cloudflare_zero_trust_access_application" "sso_self_hosted_bypass" {
  provider = cloudflare.zero_trust
  for_each = local.sso_self_hosted_bypass_apps

  account_id                 = module.contracts.cloudflare_account_id
  name                       = each.value.name
  type                       = local.sso_self_hosted_type
  domain                     = each.value.domain
  session_duration           = local.sso_self_hosted_session
  app_launcher_visible       = local.sso_self_hosted_bypass_launcher
  auto_redirect_to_identity  = local.sso_self_hosted_bypass_launcher
  enable_binding_cookie      = local.sso_self_hosted_binding
  http_only_cookie_attribute = local.sso_self_hosted_http_only
  options_preflight_bypass   = local.sso_self_hosted_preflight

  destinations = [
    {
      type = local.sso_self_hosted_dest_type
      uri  = each.value.domain
    },
  ]

  policies = [{
    id         = cloudflare_zero_trust_access_policy.secrets_api_bypass.id
    precedence = local.sso_self_hosted_priority
  }]
}

resource "vault_kv_secret_v2" "sso_access_aud" {
  for_each = local.sso_aud_exports

  mount                = local.secrets_kv_mount
  name                 = each.value.secret_path
  data_json_wo         = lookup(local.sso_aud_export_payloads, each.key, local.saas_lookup_default)
  data_json_wo_version = local.sso_aud_secret_version
}
