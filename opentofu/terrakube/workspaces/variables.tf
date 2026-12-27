# This file declares ephemeral OpenBao AppRole inputs that terrakube/workspaces reads from Terrakube workspace variables to fetch per-workspace AppRole credentials.

variable "vault_role_id" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "vault_secret_id" {
  type      = string
  sensitive = true
  ephemeral = true
}
