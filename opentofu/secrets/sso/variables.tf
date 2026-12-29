# This file declares ephemeral AppRole inputs that secrets/sso reads from Terrakube workspace variables without storing credentials in OpenTofu state.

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
