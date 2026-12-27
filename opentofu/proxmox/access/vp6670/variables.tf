# This file declares ephemeral OpenBao AppRole inputs that proxmox/access/vp6670 reads from Terrakube workspace variables without storing credentials in OpenTofu state.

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
