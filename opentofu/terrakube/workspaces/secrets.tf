# This file reads Terrakube API credentials and per-workspace 1Password tokens that terrakube/workspaces sends to Terrakube without saving secrets in state.

ephemeral "onepassword_item" "terrakube_api_token" {
  vault = module.vault_terrakube.id
  title = "terrakube-api-token"
}

ephemeral "onepassword_item" "workspace_token" {
  for_each = local.workspaces
  vault    = module.vault_terrakube.id
  title    = each.value.op_token_item
}
