# This file defines reviewed Terrakube templates that stay available until hook-free default templates finish applying.

locals {
  reviewed_templates = {
    plan = {
      name        = "reviewed-plan-only"
      description = "Preview a maintenance false positive and keep warnings visible"
      template    = "${path.module}/templates/plan-only.yaml"
    }
    apply = {
      name        = "reviewed-plan-and-apply"
      description = "Apply a reviewed maintenance false positive and keep warnings visible"
      template    = "${path.module}/templates/plan-and-apply.yaml"
    }
  }
}

resource "terrakube_organization_template" "reviewed" {
  for_each = local.reviewed_templates

  organization_id = terrakube_organization.goodkind_io.id
  name            = each.value.name
  description     = each.value.description
  version         = "1.0.0"
  content         = file(each.value.template)

  depends_on = [terrakube_team.admin]
}

output "reviewed_template_ids" {
  value = local.reviewed_template_ids
}
