# Each enrolled deployment gets a Terrakube workspace, GitHub identity checks, and executor settings.
module "terrakube" { source = "../../modules/vault/terrakube-prod/configuration" }

locals {
  enrollment = jsondecode(file("${path.root}/../../../.github/terrakube/enrollments.json"))
  deployments = {
    for deployment in flatten([for app in local.enrollment.apps : app.deployments]) :
    trimprefix(deployment.root, "opentofu/") => deployment
  }
  workspace_names = { for selector, deployment in local.deployments : selector => "${deployment.name}-deploy" }

  repository = "agoodkind/configs"
  main_ref   = "refs/heads/main"
  queue_claims = {
    for selector, deployment in local.deployments : selector => {
      sub          = "repo:${local.repository}:environment:${deployment.environment}"
      ref          = local.main_ref
      workflow_ref = "${local.repository}/.github/workflows/terrakube-queue.yml@${local.main_ref}"
    }
  }
  executor_settings = {
    TERRAKUBE_ENABLE_EPHEMERAL_EXECUTOR = "1"
    EPHEMERAL_CONFIG_ENVFROM_CONFIG_MAP = join(",", ["terrakube-executor-config", module.terrakube.executor_connection_config_map])
  }

  claims_by_workspace = { for claim in flatten([
    for selector, claims in local.queue_claims : [
      for key, value in claims : { selector = selector, key = key, value = value }
    ]
  ]) : "${claim.selector}:${claim.key}" => claim }

  settings_by_workspace = { for setting in flatten([
    for selector in keys(local.deployments) : [
      for key, value in local.executor_settings : { selector = selector, key = key, value = value }
    ]
  ]) : "${setting.selector}:${setting.key}" => setting }
}
