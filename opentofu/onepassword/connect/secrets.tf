# This file reads ephemeral 1Password Business credentials that onepassword/connect passes to Proxmox, K3s, cloudflared, and Connect.

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = "api-token"
}

ephemeral "onepassword_item" "k3s_server_token" {
  vault = module.vault_connect_service.id
  title = "k3s-server-token"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.vault_connect_service.id
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "connect_credentials" {
  vault = module.vault_connect_service.id
  title = "connect-server-credentials"
}

ephemeral "onepassword_item" "cloudflared_tunnel_token" {
  vault = module.vault_connect_service.id
  title = "cloudflared-tunnel-token"
}
