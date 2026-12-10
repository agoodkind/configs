# This file defines Terrakube organization and execution templates that homelab workspaces use for remote OpenTofu runs.

resource "terrakube_organization" "goodkind_io" {
  name           = local.organization_name
  description    = module.contracts.root_domain
  execution_mode = "remote"
}

resource "terrakube_organization_template" "plan_only" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-only"
  description     = "Run OpenTofu plan without applying changes"
  version         = "1.0.0"
  content         = file("${path.module}/templates/plan-only.yaml")
}

resource "terrakube_organization_template" "plan_and_apply" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-and-apply"
  description     = "Run OpenTofu plan and apply saved plan"
  version         = "1.0.0"
  content         = file("${path.module}/templates/plan-and-apply.yaml")
}

resource "terrakube_organization_template" "plan_approve_apply" {
  organization_id = terrakube_organization.goodkind_io.id
  name            = "plan-approve-apply"
  description     = "Run OpenTofu plan, wait for admin approval, and apply saved plan"
  version         = "1.0.0"
  content         = file("${path.module}/templates/plan-approve-apply.yaml")
}
