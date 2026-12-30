# This file defines Terrakube organization environment variables that enable and schedule ephemeral Kubernetes Job pods onto dedicated executor workers.

locals {
  ephemeral_node_selector_key         = "EPHEMERAL_CONFIG_NODE_SELECTOR_TAGS"
  ephemeral_node_selector_format      = "%s=%s"
  ephemeral_node_selector_description = "Node selector placing ephemeral Terrakube Job pods on dedicated executor workers"
  ephemeral_tolerations_key           = "EPHEMERAL_CONFIG_TOLERATIONS"
  ephemeral_toleration_operator       = "Equal"
  ephemeral_toleration_format         = "%s=%s:%s:%s"
  ephemeral_tolerations_description   = "Toleration permitting ephemeral Terrakube Job pods on tainted executor workers"

  executor_memory = "3Gi"

  ephemeral_static_org_env_variables = {
    TERRAKUBE_ENABLE_EPHEMERAL_EXECUTOR = {
      value       = "true"
      description = "Enable ephemeral Kubernetes Job execution across all workspaces in goodkind.io"
    }
    EPHEMERAL_CONFIG_ENVFROM_CONFIG_MAP = {
      value       = "terrakube-ephemeral-executor-config"
      description = "ConfigMap mounted via envFrom on ephemeral Terrakube Job pods"
    }
    EPHEMERAL_CPU_REQUEST = {
      value       = "500m"
      description = "CPU request for ephemeral Terrakube Job pods"
    }
    EPHEMERAL_MEMORY_REQUEST = {
      value       = local.executor_memory
      description = "Memory request for ephemeral Terrakube Job pods"
    }
    EPHEMERAL_MEMORY_LIMIT = {
      value       = local.executor_memory
      description = "Memory limit for ephemeral Terrakube Job pods"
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
