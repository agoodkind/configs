# This file wires shared contracts, manifest discovery, rendered HCL policies, and AppRole credential payloads for secrets/config.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

locals {
  secrets_internal_url = module.secrets_contracts.internal_url
  kv_mount             = module.secrets_contracts.kv_mount
  vault_role_id        = trimspace(var.vault_role_id)
  vault_secret_id      = trimspace(var.vault_secret_id)
  oidc_client_secret   = trimspace(ephemeral.vault_kv_secret_v2.dex_oidc_client_secret.data.value)
  dex_issuer           = format(local.dex_issuer_format, module.terrakube_contracts.dashboard_hostname)

  oidc_redirect_uris = [
    format(local.oidc_ui_callback_format, module.secrets_contracts.hostname),
    local.oidc_cli_callback,
  ]

  admin_policy_hcl    = file(format(local.path_join_format, path.module, local.admin_policy_file))
  snapshot_policy_hcl = file(format(local.path_join_format, path.module, local.snapshot_policy_file))

  access_root  = format(local.path_join_format, path.module, local.access_root_relative)
  access_files = fileset(local.access_root, local.access_glob)

  access_configs = {
    for rel_path in local.access_files :
    rel_path => jsondecode(file(format(local.path_join_format, local.access_root, rel_path)))
  }

  workspace_access = {
    for config in values(local.access_configs) :
    config.workspace => {
      read              = config.read
      write             = config.write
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
