# This file lists service keys and target 1Password Business vault names that receive scoped Cloudflare Tunnel API tokens.

# Add a new service here with one entry mapping its service key to its 1Password Business vault title.
locals {
  tunnel_token_vault_names = {
    connect_service   = "onepassword_connect"
    terrakube_service = "terrakube"
    tack_prod         = "tack_prod"
    tack_qa           = "tack_qa"
  }
}
