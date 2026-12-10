# This file defines a Cloudflare Access application that pr-review-agent operators use to read service logs through pragent-logs without a Cloudflare API token.

locals {
  pragent_logs_hostname = "pragent-logs.${module.contracts.root_domain}"
}

resource "cloudflare_zero_trust_access_policy" "pragent_logs_owner" {
  provider = cloudflare.zero_trust

  account_id = module.contracts.cloudflare_account_id
  name       = "pragent-logs owner"
  decision   = "allow"

  include = [{
    email = {
      email = module.contracts.cloudflare_owner_email
    }
  }]
}

resource "cloudflare_zero_trust_access_application" "pragent_logs" {
  provider = cloudflare.zero_trust

  account_id                  = module.contracts.cloudflare_account_id
  name                        = "pragent-logs"
  type                        = "self_hosted"
  domain                      = local.pragent_logs_hostname
  allow_authenticate_via_warp = true
  session_duration            = "24h"

  destinations = [{
    type = "public"
    uri  = local.pragent_logs_hostname
  }]

  policies = [{
    id         = cloudflare_zero_trust_access_policy.pragent_logs_owner.id
    precedence = 1
  }]
}

data "cloudflare_zero_trust_organization" "current" {
  provider = cloudflare.zero_trust

  account_id = module.contracts.cloudflare_account_id
}

output "pragent_logs_access" {
  description = "Access team domain and audience tag that the pragent-logs Worker verifies"
  value = {
    team_domain = data.cloudflare_zero_trust_organization.current.auth_domain
    audience    = cloudflare_zero_trust_access_application.pragent_logs.aud
  }
}
