# This file wires shared contracts, vault references, and workspace ID lookup maps that terrakube/workspaces uses to configure Terrakube workspaces.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "vault_terrakube" {
  source = "../../modules/contracts/vaults/terrakube"
}

locals {
  workspace_ids = {
    for name, workspace in terrakube_workspace_vcs.workspace :
    name => workspace.id
  }
}
