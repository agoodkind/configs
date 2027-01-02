# This file defines temporary OpenTofu state moves that preserve ordinary Terrakube workspace UUIDs and OpenBao variables during site-qualified renames.

moved {
  from = terrakube_workspace_vcs.workspace["p8z68"]
  to   = terrakube_workspace_vcs.workspace["suburban-p8z68-1-host"]
}

moved {
  from = terrakube_workspace_vcs.workspace["proxmox-access-p8z68"]
  to   = terrakube_workspace_vcs.workspace["suburban-p8z68-1-access"]
}

moved {
  from = terrakube_workspace_vcs.workspace["proxmox-access-r640"]
  to   = terrakube_workspace_vcs.workspace["collingwood-r640-1-access"]
}

moved {
  from = terrakube_workspace_vcs.workspace["proxmox-access-xr11"]
  to   = terrakube_workspace_vcs.workspace["collingwood-xr11-1-access"]
}

moved {
  from = terrakube_workspace_vcs.workspace["r640"]
  to   = terrakube_workspace_vcs.workspace["collingwood-r640-1-host"]
}

moved {
  from = terrakube_workspace_vcs.workspace["vp6670-guests"]
  to   = terrakube_workspace_vcs.workspace["collingwood-vp6670-1-guests"]
}

moved {
  from = terrakube_workspace_vcs.workspace["xr11"]
  to   = terrakube_workspace_vcs.workspace["collingwood-xr11-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["p8z68"]
  to   = terrakube_workspace_variable.vault_addr["suburban-p8z68-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["p8z68"]
  to   = terrakube_workspace_variable.vault_role_id["suburban-p8z68-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["p8z68"]
  to   = terrakube_workspace_variable.vault_secret_id["suburban-p8z68-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["proxmox-access-p8z68"]
  to   = terrakube_workspace_variable.vault_addr["suburban-p8z68-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["proxmox-access-p8z68"]
  to   = terrakube_workspace_variable.vault_role_id["suburban-p8z68-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["proxmox-access-p8z68"]
  to   = terrakube_workspace_variable.vault_secret_id["suburban-p8z68-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["proxmox-access-r640"]
  to   = terrakube_workspace_variable.vault_addr["collingwood-r640-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["proxmox-access-r640"]
  to   = terrakube_workspace_variable.vault_role_id["collingwood-r640-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["proxmox-access-r640"]
  to   = terrakube_workspace_variable.vault_secret_id["collingwood-r640-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["proxmox-access-xr11"]
  to   = terrakube_workspace_variable.vault_addr["collingwood-xr11-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["proxmox-access-xr11"]
  to   = terrakube_workspace_variable.vault_role_id["collingwood-xr11-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["proxmox-access-xr11"]
  to   = terrakube_workspace_variable.vault_secret_id["collingwood-xr11-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["r640"]
  to   = terrakube_workspace_variable.vault_addr["collingwood-r640-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["r640"]
  to   = terrakube_workspace_variable.vault_role_id["collingwood-r640-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["r640"]
  to   = terrakube_workspace_variable.vault_secret_id["collingwood-r640-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["vp6670-guests"]
  to   = terrakube_workspace_variable.vault_addr["collingwood-vp6670-1-guests"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["vp6670-guests"]
  to   = terrakube_workspace_variable.vault_role_id["collingwood-vp6670-1-guests"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["vp6670-guests"]
  to   = terrakube_workspace_variable.vault_secret_id["collingwood-vp6670-1-guests"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["xr11"]
  to   = terrakube_workspace_variable.vault_addr["collingwood-xr11-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["xr11"]
  to   = terrakube_workspace_variable.vault_role_id["collingwood-xr11-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["xr11"]
  to   = terrakube_workspace_variable.vault_secret_id["collingwood-xr11-1-host"]
}
