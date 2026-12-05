# Each Configs deployment gets a Terrakube workspace, a deployment template and a
# dedicated GitHub identity.

terraform {
  required_providers {
    terrakube = {
      source  = "registry.terraform.io/terrakube-io/terrakube"
      version = "0.35.0"
    }
  }
}

provider "terrakube" {
  endpoint = module.terrakube.dashboard.url
  token    = var.vault_terrakube_workspace_api_token
}

resource "terrakube_organization_template" "deploy" {
  for_each = local.deployments

  organization_id = var.terrakube_deploy_organization_id
  name            = local.workspace_names[each.key]
  description     = "Plan and apply a queued Configs revision with configsctl."
  version         = "1.0.0"
  content = templatefile("${path.module}/files/deploy.yaml.tftpl", {
    command = indent(10, trimspace(templatefile("${path.module}/files/deploy.sh.tftpl", {
      selector = each.key
    })))
  })

  lifecycle {
    precondition {
      condition = (
        local.enrollment.version == 1 &&
        can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", each.value.name)) &&
        can(regex("^opentofu/[a-z0-9][a-z0-9_-]*(/[a-z0-9][a-z0-9_-]*)+$", each.value.root)) &&
        can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", each.value.environment)) &&
        each.value.promotion_branch == "terrakube/${each.value.name}" &&
        contains(["pause", "continue"], try(each.value.on_failure, "pause"))
      )
      error_message = "Deployment enrollment requires version 1, a valid name, root, environment, a matching promotion branch, and a valid failure policy."
    }
  }
}

resource "terrakube_workspace_vcs" "deploy" {
  for_each = local.deployments

  organization_id                     = var.terrakube_deploy_organization_id
  vcs_id                              = var.terrakube_deploy_vcs_id
  name                                = local.workspace_names[each.key]
  execution_mode                      = "remote"
  repository                          = "https://github.com/${local.repository}.git"
  branch                              = each.value.promotion_branch
  folder                              = each.value.root
  template_id                         = terrakube_organization_template.deploy[each.key].id
  iac_type                            = "tofu"
  iac_version                         = module.terrakube.opentofu_version
  allow_remote_apply                  = false
  restrict_apply_to_configured_branch = true
}

resource "terrakube_federated_credential" "deploy_queue" {
  for_each = local.deployments

  name       = "configs-deploy-${each.value.name}"
  issuer_url = "https://token.actions.githubusercontent.com"
  audience   = "terrakube-deploy"
}

resource "terrakube_federated_credential_claim" "deploy_queue" {
  for_each = local.claims_by_workspace

  federated_credential_id = terrakube_federated_credential.deploy_queue[each.value.selector].id
  claim_key               = each.value.key
  claim_value             = each.value.value
}

resource "terrakube_workspace_access" "deploy_queue" {
  for_each = local.deployments

  organization_id  = var.terrakube_deploy_organization_id
  workspace_id     = terrakube_workspace_vcs.deploy[each.key].id
  name             = terrakube_federated_credential.deploy_queue[each.key].name
  role             = "custom"
  manage_job       = false
  plan_job         = true
  approve_job      = true
  destroy_job      = false
  manage_state     = false
  manage_workspace = false

  depends_on = [terrakube_federated_credential_claim.deploy_queue]
}

resource "terrakube_workspace_variable" "executor_setting" {
  for_each = local.settings_by_workspace

  organization_id = var.terrakube_deploy_organization_id
  workspace_id    = terrakube_workspace_vcs.deploy[each.value.selector].id
  key             = each.value.key
  value           = each.value.value
  category        = "ENV"
  description     = "Configure this workspace's dedicated executor job."
  hcl             = false
  sensitive       = false
}

resource "terrakube_workspace_variable" "service_account" {
  for_each = local.deployments

  organization_id  = var.terrakube_deploy_organization_id
  workspace_id     = terrakube_workspace_vcs.deploy[each.key].id
  key              = "OP_SERVICE_ACCOUNT_TOKEN_${upper(replace(each.value.name, "-", "_"))}"
  value_wo         = var.vault_terrakube_service_account_tokens[each.key]
  value_wo_version = var.terrakube_deployment_secret_versions[each.key]
  category         = "ENV"
  description      = "Read scoped credentials for this deployment."
  hcl              = false
  sensitive        = true
}

output "deployment_targets" {
  value = {
    for selector, workspace in terrakube_workspace_vcs.deploy : selector => {
      organization_id = var.terrakube_deploy_organization_id
      workspace_id    = workspace.id
      template_id     = terrakube_organization_template.deploy[selector].id
      environment     = local.deployments[selector].environment
    }
  }
}
