# This file defines Terrakube organization and canary workspace environment variables that route ephemeral Kubernetes Job pods onto dedicated executor workers.

locals {
  ephemeral_node_selector_key         = "EPHEMERAL_CONFIG_NODE_SELECTOR_TAGS"
  ephemeral_node_selector_format      = "%s=%s"
  ephemeral_node_selector_description = "Node selector placing ephemeral Terrakube Job pods on dedicated executor workers"
  ephemeral_tolerations_key           = "EPHEMERAL_CONFIG_TOLERATIONS"
  ephemeral_toleration_operator       = "Equal"
  ephemeral_toleration_format         = "%s=%s:%s:%s"
  ephemeral_tolerations_description   = "Toleration permitting ephemeral Terrakube Job pods on tainted executor workers"
  ephemeral_enable_key                = "TERRAKUBE_ENABLE_EPHEMERAL_EXECUTOR"
  ephemeral_enable_value              = "true"
  ephemeral_canary_workspace_names    = toset(["p8z68"])

  ephemeral_static_org_env_variables = {
    EPHEMERAL_CONFIG_ENVFROM_CONFIG_MAP = {
      value       = "terrakube-ephemeral-executor-config"
      description = "ConfigMap mounted via envFrom on ephemeral Terrakube Job pods"
    }
    EPHEMERAL_CPU_REQUEST = {
      value       = "500m"
      description = "CPU request for ephemeral Terrakube Job pods"
    }
    EPHEMERAL_MEMORY_REQUEST = {
      value       = "1Gi"
      description = "Memory request for ephemeral Terrakube Job pods"
    }
  }
}

resource "terrakube_organization_variable" "ephemeral_executor" {
  for_each = local.ephemeral_org_env_variables

  organization_id = terrakube_organization.goodkind_io.id
  key             = each.key
  value           = each.value.value
  description     = each.value.description
  category        = local.env_variable_category
  sensitive       = false
  hcl             = false
}

resource "terrakube_workspace_variable" "ephemeral_executor_canary" {
  for_each = local.ephemeral_canary_workspace_names

  organization_id = terrakube_organization.goodkind_io.id
  workspace_id    = lookup(local.workspace_ids, each.key, local.lookup_default)
  key             = local.ephemeral_enable_key
  value           = local.ephemeral_enable_value
  description     = "Enable ephemeral Kubernetes Job execution for canary workspace ${each.key}"
  category        = local.env_variable_category
  sensitive       = false
  hcl             = false
}
