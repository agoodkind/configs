# This file declares Terrakube VCS workspaces and scoped 1Password environment tokens that terrakube/workspaces manages.

resource "terrakube_workspace_vcs" "workspace" {
  for_each = local.workspaces

  organization_id                     = terrakube_organization.goodkind_io.id
  name                                = each.key
  description                         = each.value.description
  execution_mode                      = "remote"
  repository                          = local.repository_url
  branch                              = local.repository_branch
  folder                              = each.value.folder
  template_id                         = terrakube_organization_template.plan_and_apply.id
  iac_type                            = "tofu"
  iac_version                         = local.tofu_version
  allow_remote_apply                  = false
  restrict_apply_to_configured_branch = false
  require_approve_to_apply            = true

  depends_on = [terrakube_team.admin]
}

resource "terrakube_workspace_variable" "op_service_account_token" {
  for_each = local.workspaces

  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = terrakube_workspace_vcs.workspace[each.key].id
  key              = "OP_SERVICE_ACCOUNT_TOKEN"
  value_wo         = trimspace(ephemeral.onepassword_item.workspace_token[each.key].password)
  value_wo_version = each.value.token_version
  description      = "Read-only 1Password service account token for ${each.key}"
  category         = "ENV"
  sensitive        = true
  hcl              = false
}
