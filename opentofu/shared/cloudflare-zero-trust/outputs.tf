# This file exports Cloudflare Access team domain and application audience values that pragent-logs operators use to configure JWT verification in pr-review-agent.

output "pragent_logs_access" {
  description = "Access team domain and audience tag that pragent-logs Worker verifies"
  value = {
    team_domain = data.cloudflare_zero_trust_organization.current.auth_domain
    audience    = cloudflare_zero_trust_access_application.pragent_logs.aud
  }
}
