# This file defines Terrakube organization and execution templates that homelab workspaces use for remote OpenTofu runs.

locals {
  organization_name       = "goodkind"
  github_app_id           = "6462752"
  github_deploy_team_name = "github-configs-deploy"
  github_oidc_issuer_url  = "https://token.actions.githubusercontent.com"
  github_oidc_audience    = "terrakube-deploy"

  github_deploy_oidc_claims = {
    repository       = "agoodkind/configs"
    ref              = "refs/heads/main"
    job_workflow_ref = "agoodkind/configs/.github/workflows/terrakube-apply.yml@refs/heads/main"
  }

  github_plan_team_name     = "github-configs-plan"
  github_plan_oidc_audience = "terrakube-plan"

  github_plan_oidc_claims = {
    repository = "agoodkind/configs"
    event_name = "pull_request"
    base_ref   = "main"
    sub        = "repo:agoodkind/configs:pull_request"
  }
}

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

resource "terrakube_vcs" "github" {
  organization_id        = terrakube_organization.goodkind_io.id
  name                   = "goodkind-terrakube"
  description            = "Terrakube reads agoodkind/configs and posts workspace run statuses on GitHub commits."
  vcs_type               = "GITHUB"
  connection_type        = "STANDALONE"
  client_id              = local.github_app_id
  private_key_wo         = local.github_app_private_key
  private_key_wo_version = 1

  depends_on = [terrakube_team.admin]
}

resource "terrakube_team" "infra_admins" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = module.sso_contracts.admin_group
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

resource "terrakube_team" "github_configs_plan" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = local.github_plan_team_name
  manage_job      = false
  plan_job        = true
  approve_job     = false
  destroy_job     = false
}

resource "terrakube_federated_credential" "github_configs_plan" {
  name       = terrakube_team.github_configs_plan.name
  issuer_url = local.github_oidc_issuer_url
  audience   = local.github_plan_oidc_audience
}

resource "terrakube_federated_credential_claim" "github_configs_plan" {
  for_each = local.github_plan_oidc_claims

  federated_credential_id = terrakube_federated_credential.github_configs_plan.id
  claim_key               = each.key
  claim_value             = each.value
}

resource "terrakube_organization_template" "plan_only" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-only"
  description     = "Run OpenTofu plan without applying changes"
  version         = "1.0.0"
  content         = templatefile("${path.module}/templates/plan-only.yaml", { maintenance_script = local.maintenance_script })

  depends_on = [terrakube_team.admin]
}

resource "terrakube_organization_template" "plan_and_apply" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-and-apply"
  description     = "Run OpenTofu plan and apply saved plan"
  version         = "1.0.0"
  content         = templatefile("${path.module}/templates/plan-and-apply.yaml", { maintenance_script = local.maintenance_script })

  depends_on = [terrakube_team.admin]
}

resource "terrakube_organization_template" "plan_approve_apply" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-approve-apply"
  description     = "Run OpenTofu plan, wait for admin approval, and apply saved plan"
  version         = "1.0.0"
  content         = templatefile("${path.module}/templates/plan-approve-apply.yaml", { maintenance_script = local.maintenance_script })

  depends_on = [terrakube_team.admin]
}
