# This file defines Terrakube organization and execution templates that homelab workspaces use for remote OpenTofu runs.

resource "terrakube_organization" "goodkind_io" {
  name           = local.organization_name
  description    = module.contracts.root_domain
  execution_mode = "remote"
}

resource "terrakube_team" "admin" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "TERRAKUBE_ADMIN"
  role            = "admin"
}

resource "terrakube_team" "github_configs_deploy" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = local.github_deploy_team_name
  manage_job      = true
  plan_job        = true
  approve_job     = true
  destroy_job     = false
}

resource "terrakube_federated_credential" "github_configs_deploy" {
  name       = terrakube_team.github_configs_deploy.name
  issuer_url = local.github_oidc_issuer_url
  audience   = local.github_oidc_audience
}

resource "terrakube_federated_credential_claim" "github_configs_deploy" {
  for_each = local.github_deploy_oidc_claims

  federated_credential_id = terrakube_federated_credential.github_configs_deploy.id
  claim_key               = each.key
  claim_value             = each.value
}

resource "terrakube_organization_template" "plan_only" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-only"
  description     = "Run OpenTofu plan without applying changes"
  version         = "1.0.0"
  content         = file("${path.module}/templates/plan-only.yaml")

  depends_on = [terrakube_team.admin]
}

resource "terrakube_organization_template" "plan_and_apply" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-and-apply"
  description     = "Run OpenTofu plan and apply saved plan"
  version         = "1.0.0"
  content         = file("${path.module}/templates/plan-and-apply.yaml")

  depends_on = [terrakube_team.admin]
}

resource "terrakube_organization_template" "plan_approve_apply" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-approve-apply"
  description     = "Run OpenTofu plan, wait for admin approval, and apply saved plan"
  version         = "1.0.0"
  content         = file("${path.module}/templates/plan-approve-apply.yaml")

  depends_on = [terrakube_team.admin]
}
