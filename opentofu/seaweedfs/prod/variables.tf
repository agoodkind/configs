# `./configsctl tofu` sets each variable named vault_* from the 1Password secret key
# with the same name.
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
