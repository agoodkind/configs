# This file moves suburban-host Terrakube workspace and Connect variable state addresses to p8z68 during host workspace rename.

moved {
  from = terrakube_workspace_vcs.workspace["suburban-host"]
  to   = terrakube_workspace_vcs.workspace["p8z68"]
}

moved {
  from = terrakube_workspace_variable.op_connect_host["suburban-host"]
  to   = terrakube_workspace_variable.op_connect_host["p8z68"]
}

moved {
  from = terrakube_workspace_variable.op_connect_token["suburban-host"]
  to   = terrakube_workspace_variable.op_connect_token["p8z68"]
}
