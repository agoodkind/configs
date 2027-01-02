# This file wires shared contracts, manifest discovery, rendered HCL policies, and AppRole credential payloads for ordinary workspaces in secrets/workspaces.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  kv_mount        = module.secrets_contracts.kv_mount
  vault_role_id   = trimspace(var.vault_role_id)
  vault_secret_id = trimspace(var.vault_secret_id)

  access_root  = format(local.path_join_format, path.module, local.access_root_relative)
  access_files = fileset(local.access_root, local.access_yaml_glob)

  access_configs = {
    for rel_path in local.access_files :
    rel_path => yamldecode(file(format(local.path_join_format, local.access_root, rel_path)))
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

  discovered_workspace_access = {
    for config in values(local.access_configs) :
    config.workspace => {
      read                       = sort(distinct(config.read))
      write                      = sort(distinct(concat(config.write, lookup(local.delegated_writes_by_workspace, config.workspace, local.empty_list))))
      ordinary_policy_name       = format(local.ordinary_policy_prefix_format, config.workspace)
      ordinary_role_name         = format(local.ordinary_role_prefix_format, config.workspace)
      ordinary_secret_id_version = lookup(local.secret_id_version_overrides, config.workspace, local.ordinary_secret_id_version)
    }
    if lookup(config, local.tier_key, local.tier_default) == local.managed_tier
  }

  forward_alias_workspace_access = {
    for source_name, alias_name in local.workspace_aliases :
    alias_name => {
      read                       = lookup(local.discovered_workspace_access, source_name, local.empty_map).read
      write                      = lookup(local.discovered_workspace_access, source_name, local.empty_map).write
      ordinary_policy_name       = format(local.ordinary_policy_prefix_format, alias_name)
      ordinary_role_name         = format(local.ordinary_role_prefix_format, alias_name)
      ordinary_secret_id_version = lookup(local.secret_id_version_overrides, alias_name, local.ordinary_secret_id_version)
    }
    if contains(keys(local.discovered_workspace_access), source_name) && !contains(keys(local.discovered_workspace_access), alias_name)
  }

  reverse_alias_workspace_access = {
    for source_name, alias_name in local.workspace_aliases :
    source_name => {
      read                       = lookup(local.discovered_workspace_access, alias_name, local.empty_map).read
      write                      = lookup(local.discovered_workspace_access, alias_name, local.empty_map).write
      ordinary_policy_name       = format(local.ordinary_policy_prefix_format, source_name)
      ordinary_role_name         = format(local.ordinary_role_prefix_format, source_name)
      ordinary_secret_id_version = lookup(local.secret_id_version_overrides, source_name, local.ordinary_secret_id_version)
    }
    if contains(keys(local.discovered_workspace_access), alias_name) && !contains(keys(local.discovered_workspace_access), source_name)
  }

  workspace_access = merge(
    local.discovered_workspace_access,
    local.forward_alias_workspace_access,
    local.reverse_alias_workspace_access,
  )

  workspace_policies = {
    for workspace, config in local.workspace_access :
    workspace => trimspace(templatefile(format(local.path_join_format, path.module, local.workspace_policy_template), {
      kv_mount = local.kv_mount
      read     = config.read
      write    = config.write
    }))
  }

  ordinary_workspace_policy_names = {
    for workspace, policy in vault_policy.ordinary :
    workspace => policy.name
  }

  ordinary_workspace_token_policies = {
    for workspace in keys(local.workspace_access) :
    workspace => concat(
      [lookup(local.ordinary_workspace_policy_names, workspace, local.lookup_default)],
      lookup(local.workspace_extra_policy_names, workspace, local.empty_list),
    )
  }

  ordinary_workspace_role_names = {
    for workspace, role in vault_approle_auth_backend_role.ordinary :
    workspace => role.role_name
  }

  ordinary_workspace_approle_paths = {
    for workspace in keys(local.workspace_access) :
    workspace => format(local.ordinary_approle_secret_format, workspace)
  }

  ordinary_workspace_approle_payloads = {
    for workspace, role in vault_approle_auth_backend_role.ordinary :
    workspace => jsonencode({
      role_id   = role.role_id
      secret_id = lookup(local.ordinary_workspace_secret_ids, workspace, local.lookup_default)
    })
  }

  ordinary_workspace_secret_ids = {
    for workspace, secret_id in vault_approle_auth_backend_role_secret_id.ordinary :
    workspace => secret_id.secret_id
  }
}
