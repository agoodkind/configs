# This file defines temporary OpenTofu state moves that preserve protected Terrakube workspace UUIDs, variables, and policy attachments during site-qualified renames.

moved {
  from = terrakube_workspace_vcs.workspace["proxmox-access-vp6670"]
  to   = terrakube_workspace_vcs.workspace["collingwood-vp6670-1-access"]
}

moved {
  from = terrakube_workspace_vcs.workspace["vp6670"]
  to   = terrakube_workspace_vcs.workspace["collingwood-vp6670-1-host"]
}

moved {
  from = terrakube_workspace_vcs.workspace["vp6670-infra"]
  to   = terrakube_workspace_vcs.workspace["collingwood-vp6670-1-bootstrap"]
}

moved {
  from = terrakube_policy_attachment.workspace["proxmox-access-vp6670"]
  to   = terrakube_policy_attachment.workspace["collingwood-vp6670-1-access"]
}

moved {
  from = terrakube_policy_attachment.workspace["vp6670"]
  to   = terrakube_policy_attachment.workspace["collingwood-vp6670-1-host"]
}

moved {
  from = terrakube_policy_attachment.workspace["vp6670-infra"]
  to   = terrakube_policy_attachment.workspace["collingwood-vp6670-1-bootstrap"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["proxmox-access-vp6670"]
  to   = terrakube_workspace_variable.vault_addr["collingwood-vp6670-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["proxmox-access-vp6670"]
  to   = terrakube_workspace_variable.vault_role_id["collingwood-vp6670-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["proxmox-access-vp6670"]
  to   = terrakube_workspace_variable.vault_secret_id["collingwood-vp6670-1-access"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["vp6670"]
  to   = terrakube_workspace_variable.vault_addr["collingwood-vp6670-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["vp6670"]
  to   = terrakube_workspace_variable.vault_role_id["collingwood-vp6670-1-host"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["vp6670"]
  to   = terrakube_workspace_variable.vault_secret_id["collingwood-vp6670-1-host"]
}
