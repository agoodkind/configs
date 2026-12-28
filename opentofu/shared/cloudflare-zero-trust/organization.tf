# This file defines Cloudflare Access organization settings and App Launcher that all Access applications use for sign-in and second-factor enrollment.

resource "cloudflare_zero_trust_organization" "goodkind_io" {
  provider = cloudflare.zero_trust

  account_id  = module.contracts.cloudflare_account_id
  name        = module.contracts.root_domain
  auth_domain = local.cloudflare_zero_trust_team_domain

  # Google Workspace enforces MFA at the identity provider rather than requiring a second Cloudflare prompt.
  mfa_required_for_all_apps = false
  mfa_config = {
    allowed_authenticators = ["biometrics", "security_key", "totp"]
    session_duration       = "24h"
  }

  allow_authenticate_via_warp                 = true
  warp_auth_session_duration                  = "8h"
  warp_auth_non_browser_401                   = false
  user_seat_expiration_inactive_time          = "2190h"
  is_ui_read_only                             = false
  disable_end_user_app_creation               = false
  strict_service_token_auth                   = false
  deny_unmatched_requests                     = false
  deny_unmatched_requests_exempted_zone_names = []
}

# People enroll second factors through App Launcher.
resource "cloudflare_zero_trust_access_application" "app_launcher" {
  provider = cloudflare.zero_trust

  account_id       = module.contracts.cloudflare_account_id
  type             = "app_launcher"
  session_duration = "24h"

  policies = [{
    id         = local.warp_login_policy_ids.goodkind_io_gworkspace
    precedence = 1
  }]
}
