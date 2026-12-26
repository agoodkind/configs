# This file defines Cloudflare Access application settings that operators use to sign in to OpenBao UI and API through Google Workspace SSO.

locals {
  secrets_access_app_name        = "Secrets"
  secrets_access_app_type        = "self_hosted"
  secrets_access_session         = "24h"
  secrets_access_launcher        = true
  secrets_access_auto_redirect   = false
  secrets_access_binding_cookie  = false
  secrets_access_http_only       = true
  secrets_access_preflight       = false
  secrets_access_dest_type       = "public"
  secrets_access_policy_priority = 1
}

resource "cloudflare_zero_trust_access_application" "secrets" {
  provider = cloudflare.zero_trust

  account_id                 = module.contracts.cloudflare_account_id
  name                       = local.secrets_access_app_name
  type                       = local.secrets_access_app_type
  domain                     = local.secrets_hostname
  session_duration           = local.secrets_access_session
  app_launcher_visible       = local.secrets_access_launcher
  auto_redirect_to_identity  = local.secrets_access_auto_redirect
  enable_binding_cookie      = local.secrets_access_binding_cookie
  http_only_cookie_attribute = local.secrets_access_http_only
  options_preflight_bypass   = local.secrets_access_preflight

  destinations = [
    {
      type = local.secrets_access_dest_type
      uri  = local.secrets_hostname
    },
  ]

  policies = [{
    id         = local.warp_login_policy_ids.goodkind_io_gworkspace
    precedence = local.secrets_access_policy_priority
  }]
}
