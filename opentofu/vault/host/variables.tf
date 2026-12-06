variable "vault_proxmox_acme_cloudflare_token" {
  description = "Cloudflare DNS token that the production vault host uses for ACME DNS challenges"
  type        = string
  sensitive   = true
}

# `./configsctl tofu` sets each variable named vault_* from the 1Password secret key
# with the same name.
variable "vault_proxmox_token_secret" {
  description = "Secret of the Proxmox API token for the production vault host"
  type        = string
  sensitive   = true
}

variable "vault_smtp2go_api_key" {
  type      = string
  sensitive = true
}

variable "vault_tofu_state_passphrase" {
  description = "Passphrase that encrypts the OpenTofu state and plan files"
  type        = string
  sensitive   = true
}
