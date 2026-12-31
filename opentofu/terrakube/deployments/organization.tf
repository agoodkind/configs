# This file looks up existing Terrakube organization, GitHub VCS connection, and execution template IDs that terrakube/deployments attaches to ordinary workspaces.

locals {
  organization_name            = "goodkind"
  vcs_name                     = "goodkind-terrakube"
  plan_and_apply_template_name = "plan-and-apply"
}

data "terrakube_organization" "goodkind_io" {
  name = local.organization_name
}

data "terrakube_vcs" "github" {
  organization_id = data.terrakube_organization.goodkind_io.id
  name            = local.vcs_name
}

data "terrakube_organization_template" "plan_and_apply" {
  organization_id = data.terrakube_organization.goodkind_io.id
  name            = local.plan_and_apply_template_name
}
