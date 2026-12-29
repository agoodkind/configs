# This file wires shared contracts, manifest discovery, rendered HCL policies, and AppRole credential payloads for secrets/config.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "sso_contracts" {
  source = "../../modules/contracts/sso-oidc"
}

locals {
  secrets_internal_url = module.secrets_contracts.internal_url
  kv_mount             = module.secrets_contracts.kv_mount
  vault_role_id        = trimspace(var.vault_role_id)
  vault_secret_id      = trimspace(var.vault_secret_id)
  oidc_discovery_url   = trimspace(tostring(data.vault_kv_secret_v2.cloudflare_oidc_client.data.issuer_url))
  oidc_client_id       = trimspace(tostring(data.vault_kv_secret_v2.cloudflare_oidc_client.data.client_id))
  oidc_client_secret   = trimspace(tostring(data.vault_kv_secret_v2.cloudflare_oidc_client.data.client_secret))
  admin_group          = module.sso_contracts.admin_group

  oidc_redirect_uris = [
    format(local.oidc_ui_callback_format, module.secrets_contracts.hostname),
    local.oidc_cli_callback,
  ]

  admin_policy_hcl       = file(format(local.path_join_format, path.module, local.admin_policy_file))
  oidc_config_policy_hcl = file(format(local.path_join_format, path.module, local.oidc_config_policy_file))
  snapshot_policy_hcl    = file(format(local.path_join_format, path.module, local.snapshot_policy_file))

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

  workspace_access = {
    for config in values(local.access_configs) :
    config.workspace => {
      read              = sort(distinct(config.read))
      write             = sort(distinct(concat(config.write, lookup(local.delegated_writes_by_workspace, config.workspace, local.empty_list))))
      policy_name       = format(local.workspace_policy_prefix_format, config.workspace)
      secret_id_version = lookup(local.secret_id_version_overrides, config.workspace, local.default_secret_id_version)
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
    (local.oidc_config_policy_name) = vault_policy.oidc_config.name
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
