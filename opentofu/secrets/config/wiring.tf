# This file wires shared contracts, manifest discovery, rendered HCL policies, and AppRole credential payloads for secrets/config.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "maintenance" {
  source = "../../modules/contracts/maintenance"
}

locals {
  secrets_internal_url = module.secrets_contracts.internal_url
  kv_mount             = module.secrets_contracts.kv_mount
  vault_role_id        = trimspace(var.vault_role_id)
  vault_secret_id      = trimspace(var.vault_secret_id)

  restricted_workspace_names = module.maintenance.restricted_workspace_names

  admin_policy_hcl       = file(format(local.path_join_format, path.module, local.admin_policy_file))
  oidc_config_policy_hcl = file(format(local.path_join_format, path.module, local.oidc_config_policy_file))
  snapshot_policy_hcl    = file(format(local.path_join_format, path.module, local.snapshot_policy_file))

  workspace_manager_policy_hcl = trimspace(templatefile(format(local.path_join_format, path.module, local.workspace_manager_policy_file), {
    kv_mount              = local.kv_mount
    approle_prefix        = local.approle_secret_prefix
    restricted_workspaces = local.restricted_workspace_names
  }))

  terrakube_deployments_policy_hcl = trimspace(templatefile(format(local.path_join_format, path.module, local.terrakube_deployments_policy_file), {
    kv_mount              = local.kv_mount
    approle_prefix        = local.approle_secret_prefix
    restricted_workspaces = local.restricted_workspace_names
  }))

  access_configs = {
    (local.proxmox_access_vp6670_key) = yamldecode(file(format(local.path_join_format, path.module, local.proxmox_access_vp6670_manifest)))
    (local.secrets_workspaces_key)    = yamldecode(file(format(local.path_join_format, path.module, local.secrets_workspaces_manifest)))
    (local.terrakube_deployments_key) = yamldecode(file(format(local.path_join_format, path.module, local.terrakube_deployments_manifest)))
    (local.terrakube_service_key)     = yamldecode(file(format(local.path_join_format, path.module, local.terrakube_service_manifest)))
    (local.terrakube_workspaces_key)  = yamldecode(file(format(local.path_join_format, path.module, local.terrakube_workspaces_manifest)))
    (local.vp6670_key)                = yamldecode(file(format(local.path_join_format, path.module, local.vp6670_manifest)))
  }

  delegated_writes = flatten([
    for config in values(local.access_configs) : [
      for prefix, writer_workspaces in lookup(config, local.writers_key, local.empty_map) : [
        for writer_workspace in writer_workspaces : {
          workspace = writer_workspace
          prefix    = prefix
        }
      ]
      if contains(concat(config.read, config.write), prefix)
    ]
  ])

  delegated_writes_by_workspace = {
    for entry in local.delegated_writes :
    entry.workspace => entry.prefix...
  }

  workspace_manifests = {
    for config in values(local.access_configs) :
    config.workspace => config
  }

  workspace_access = {
    for workspace, config in merge(local.workspace_manifests, {
      for alias, source in module.maintenance.protected_approle_aliases :
      alias => lookup(local.workspace_manifests, source, local.lookup_default)
    }) :
    workspace => {
      read              = sort(distinct(config.read))
      write             = sort(distinct(concat(config.write, lookup(local.delegated_writes_by_workspace, config.workspace, local.empty_list))))
      policy_name       = format(local.workspace_policy_prefix_format, workspace)
      secret_id_version = lookup(local.secret_id_version_overrides, workspace, local.default_secret_id_version)
    }
  }

  workspace_policies = {
    for workspace, config in local.workspace_access :
    workspace => trimspace(templatefile(format(local.path_join_format, path.module, local.workspace_policy_template), {
      kv_mount = local.kv_mount
      read     = config.read
      write    = config.write
    }))
  }

  workspace_policy_names = {
    for workspace, policy in vault_policy.workspace :
    workspace => policy.name
  }

  named_extra_policies = {
    (local.workspace_manager_policy_name)     = vault_policy.workspace_manager.name
    (local.terrakube_deployments_policy_name) = vault_policy.terrakube_deployments.name
  }

  workspace_token_policies = {
    for workspace in keys(local.workspace_access) :
    workspace => concat(
      [lookup(local.workspace_policy_names, workspace, local.lookup_default)],
      [
        for policy_key in lookup(local.workspace_extra_policy_names, workspace, local.empty_list) :
        lookup(local.named_extra_policies, policy_key, local.lookup_default)
      ],
    )
  }

  workspace_role_names = {
    for workspace, role in vault_approle_auth_backend_role.workspace :
    workspace => role.role_name
  }

  workspace_approle_paths = {
    for workspace in keys(local.workspace_access) :
    workspace => format(local.approle_secret_path_format, workspace)
  }

  workspace_approle_payloads = {
    for workspace, role in vault_approle_auth_backend_role.workspace :
    workspace => jsonencode({
      role_id   = role.role_id
      secret_id = lookup(local.workspace_secret_ids, workspace, local.lookup_default)
    })
  }

  workspace_secret_ids = {
    for workspace, secret_id in vault_approle_auth_backend_role_secret_id.workspace :
    workspace => secret_id.secret_id
  }
}
