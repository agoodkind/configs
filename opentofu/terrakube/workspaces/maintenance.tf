# This file defines maintenance inspection mode and script template path that Terrakube execution templates embed.

locals {
  maintenance_mode     = "enforce"
  maintenance_template = "${path.module}/files/maintenance.sh.tftpl"
}

locals {
  reviewed_mode = "report"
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
  content         = templatefile(each.value.template, { maintenance_script = local.reviewed_script })

  depends_on = [terrakube_team.admin]
}

output "reviewed_template_ids" {
  value = local.reviewed_template_ids
}
