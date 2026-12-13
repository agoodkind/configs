# This file derives workspace ID lookup maps that terrakube/workspaces exports from managed Terrakube workspace resources.

locals {
  workspace_ids = {
    for name, workspace in terrakube_workspace_vcs.workspace :
    name => workspace.id
  }
}
