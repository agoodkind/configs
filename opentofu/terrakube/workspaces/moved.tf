# This file moves suburban-host Terrakube workspace and token variable state addresses to p8z68 during host workspace rename.

moved {
  from = terrakube_workspace_vcs.workspace["suburban-host"]
  to   = terrakube_workspace_vcs.workspace["p8z68"]
}

moved {
  from = terrakube_workspace_variable.op_service_account_token["suburban-host"]
  to   = terrakube_workspace_variable.op_service_account_token["p8z68"]
}
