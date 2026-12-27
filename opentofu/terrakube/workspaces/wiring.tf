# This file wires shared contracts and derived workspace authentication maps that terrakube/workspaces passes to Terrakube resources.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "onepassword_connect_contracts" {
  source      = "../../modules/contracts/onepassword-connect"
  root_domain = module.contracts.root_domain
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  workspace_ids = {
    for name, workspace in terrakube_workspace_vcs.workspace :
    name => workspace.id
  }

  workspace_state_keys = {
    for name, id in local.workspace_ids :
    name => format(local.state_key_format, terrakube_organization.goodkind_io.id, id)
  }

  workspace_token_values = {
    for name, item in ephemeral.onepassword_item.workspace_token :
    name => trimspace(item.password)
  }

  onepassword_token_workspaces = {
    for name, workspace in local.workspaces :
    name => workspace
    if workspace.auth_mode != local.bootstrap_auth_mode
  }

  service_account_workspaces = {
    for name, workspace in local.workspaces :
    name => workspace
    if workspace.auth_mode == local.service_account_auth_mode
  }

  connect_workspaces = {
    for name, workspace in local.workspaces :
    name => workspace
    if workspace.auth_mode == local.connect_auth_mode
  }

  connect_host_url       = format(local.connect_host_url_format, module.onepassword_connect_contracts.hostname)
  terrakube_api_endpoint = format(local.terrakube_api_endpoint_format, module.terrakube_contracts.api_hostname)
  terrakube_api_token    = trimspace(ephemeral.onepassword_item.terrakube_api_token.password)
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
}
