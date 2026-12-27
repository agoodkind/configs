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

  connect_host_url = format(local.connect_host_url_format, module.onepassword_connect_contracts.hostname)
}
