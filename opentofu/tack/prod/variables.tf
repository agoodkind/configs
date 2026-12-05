# `./configsctl tofu` sets each variable named vault_* from the 1Password secret key
# with the same name.
variable "vault_smtp2go_api_key" {
  description = "SMTP2GO API key for the pveguest provider"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vp6670_proxmox_token_secret" {
  description = "Secret of the Proxmox API token for the production VP6670 host"
  type        = string
  sensitive   = true
}

variable "vault_tofu_state_passphrase" {
  description = "Passphrase that encrypts the OpenTofu state and plan files"
  type        = string
  sensitive   = true
}

variable "proxmox_vp6670_token_id" {
  description = "Proxmox token principal in user@realm!token format."
  type        = string
  sensitive   = true
  ephemeral   = true
}
