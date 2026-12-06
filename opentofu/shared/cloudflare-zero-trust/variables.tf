variable "vault_cloudflare_tunnel_api_token" {
  description = "Cloudflare API token that manages cloudflared tunnels in the homelab account."
  type        = string
  sensitive   = true
}

variable "vault_cloudflare_tunnel_routes_api_token" {
  description = "Cloudflare private routes API token supplied by 1Password."
  type        = string
  sensitive   = true
}

variable "vault_cloudflare_zero_trust_api_token" {
  description = "Cloudflare Zero Trust API token supplied by 1Password."
  type        = string
  sensitive   = true
}

variable "vault_tofu_state_passphrase" {
  description = "Passphrase that encrypts the OpenTofu state and plan files"
  type        = string
  sensitive   = true
}
