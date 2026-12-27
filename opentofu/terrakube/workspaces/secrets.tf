# This file looks up 1Password Business vault terrakube_workspaces by name and reads Terrakube API credentials and per-workspace tokens without saving secrets in state.

locals {
  terrakube_workspaces_vault_name = "terrakube_workspaces"
  terrakube_api_token_title       = "terrakube-api-token"
}

data "onepassword_vault" "terrakube_workspaces" {
  name = local.terrakube_workspaces_vault_name
}

ephemeral "onepassword_item" "terrakube_api_token" {
  vault = data.onepassword_vault.terrakube_workspaces.uuid
  title = local.terrakube_api_token_title
}

ephemeral "onepassword_item" "workspace_token" {
  for_each = local.onepassword_token_workspaces
  vault    = data.onepassword_vault.terrakube_workspaces.uuid
  title    = each.value.op_token_item
}
