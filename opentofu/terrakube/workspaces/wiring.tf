# This file wires shared contracts and derived OpenBao AppRole credential maps that terrakube/workspaces passes to Terrakube resources.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "executor_placement" {
  source = "../../modules/contracts/kubernetes/infra-executors"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "sso_contracts" {
  source = "../../modules/contracts/sso-oidc"
}

module "maintenance" {
  source = "../../modules/contracts/maintenance"
}

locals {
  maintenance_roles  = module.maintenance.protected_workspaces
  maintenance_guests = module.maintenance.protected_guests

  maintenance_policy = base64encode(jsonencode({
    workspaces = local.maintenance_roles
    guests     = local.maintenance_guests
  }))

  maintenance_script = templatefile(local.maintenance_template, {
    mode   = local.maintenance_mode
    policy = local.maintenance_policy
  })

  reviewed_script = templatefile(local.maintenance_template, {
    mode   = local.reviewed_mode
    policy = local.maintenance_policy
  })

  reviewed_template_ids = {
    for key, template in terrakube_organization_template.reviewed : key => template.id
  }

  workspace_ids = {
    for name, workspace in terrakube_workspace_vcs.workspace :
    name => workspace.id
  }

  policy_set_ids = {
    (local.policy_common_guardrails_key)    = terrakube_policy_set.common_guardrails.id
    (local.policy_critical_graph_key)       = terrakube_policy_set.protected_critical_graph.id
    (local.policy_additive_credentials_key) = terrakube_policy_set.protected_additive_credentials.id
  }

  policy_set_parameters = merge(
    {
      for param_id, entry in local.policy_parameter_inputs :
      param_id => {
        policy_set_id = lookup(local.policy_set_ids, entry.bundle_key, local.lookup_default)
        key           = entry.key
        value         = jsonencode(entry.value)
        description   = entry.description
      }
      if entry.encode_json
    },
    {
      for param_id, entry in local.policy_parameter_inputs :
      param_id => {
        policy_set_id = lookup(local.policy_set_ids, entry.bundle_key, local.lookup_default)
        key           = entry.key
        value         = entry.value
        description   = entry.description
      }
      if !entry.encode_json
    },
  )

  workspace_policy_attachments = {
    for name, workspace in local.workspaces :
    name => {
      policy_set_id = lookup(
        local.policy_set_ids,
        lookup(workspace, local.policy_bundle_key, local.policy_bundle_default),
        local.lookup_default,
      )
      workspace_id = lookup(local.workspace_ids, name, local.lookup_default)
    }
    if lookup(workspace, local.policy_bundle_key, local.policy_bundle_default) != local.policy_bundle_default
  }

  workspace_state_keys = {
    for name, id in local.workspace_ids :
    name => format(local.state_key_format, terrakube_organization.goodkind_io.id, id)
  }

  github_app_private_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.github_app.data.private_key))
  terrakube_api_endpoint = format(local.terrakube_api_endpoint_format, module.terrakube_contracts.api_hostname)
  terrakube_api_token    = trimspace(tostring(ephemeral.vault_kv_secret_v2.terrakube_api_token.data.value))
  secrets_internal_url   = module.secrets_contracts.internal_url
  secrets_kv_mount       = module.secrets_contracts.kv_mount
  vault_role_id          = trimspace(var.vault_role_id)
  vault_secret_id        = trimspace(var.vault_secret_id)

  secrets_enabled_workspaces = {
    for name, workspace in local.workspaces :
    name => workspace
    if lookup(workspace, local.secrets_access_key, local.secrets_access_default)
  }

  workspace_approle_paths = {
    for name in keys(local.secrets_enabled_workspaces) :
    name => format(local.approle_secret_path_format, name)
  }

  workspace_approle_role_ids = {
    for name, item in ephemeral.vault_kv_secret_v2.workspace_approle :
    name => trimspace(tostring(item.data.role_id))
  }

  workspace_approle_secret_ids = {
    for name, item in ephemeral.vault_kv_secret_v2.workspace_approle :
    name => trimspace(tostring(item.data.secret_id))
  }

  ephemeral_node_selector_value = format(
    local.ephemeral_node_selector_format,
    module.executor_placement.worker.key,
    module.executor_placement.worker.value,
  )

  ephemeral_toleration_value = format(
    local.ephemeral_toleration_format,
    module.executor_placement.worker.key,
    module.executor_placement.worker.value,
    local.ephemeral_toleration_operator,
    module.executor_placement.worker.effect,
  )

  ephemeral_org_env_variables = merge(local.ephemeral_static_org_env_variables, {
    (local.ephemeral_node_selector_key) = {
      value       = local.ephemeral_node_selector_value
      description = local.ephemeral_node_selector_description
    }
    (local.ephemeral_tolerations_key) = {
      value       = local.ephemeral_toleration_value
      description = local.ephemeral_tolerations_description
    }
  })
}
