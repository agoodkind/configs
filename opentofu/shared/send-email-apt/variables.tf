variable "vault_cloudflare_api_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "vault_cloudflare_pages_api_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "vault_tofu_state_passphrase" {
  type      = string
  sensitive = true
}
