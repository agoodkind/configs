variable "cloudflare_account_id" {
  description = "Cloudflare account that owns the Zero Trust objects. Stable and not a secret."
  type        = string
  default     = "ee7d7ca7d611ef8c2a07885e8362de0c"
}

variable "cloudflare_owner_email" {
  description = "Identity the Cloudflare device profiles match on"
  type        = string
  default     = "alex@goodkind.io"
}

variable "vp6670_proxmox_acme_cloudflare_token" {
  description = "Cloudflare DNS token that the production VP6670 host uses for ACME DNS challenges"
  type        = string
  sensitive   = true
}

# configsctl reads credentials from 1Password fields with matching variable names.
variable "vp6670_proxmox_token_secret" {
  description = "Secret of the Proxmox API token for the production VP6670 host"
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
