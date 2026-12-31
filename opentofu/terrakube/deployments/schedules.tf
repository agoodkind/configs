# Terrakube refreshes Cloudflare’s GitHub webhook IP allowlist every six hours.

resource "terrakube_workspace_schedule" "broker_webhooks" {
  workspace_id = local.workspace_ids.shared-cloudflare-waf-silver-flare
  template_id  = data.terrakube_organization_template.plan_and_apply.id
  schedule     = "0 17 0/6 * * ?"
}
