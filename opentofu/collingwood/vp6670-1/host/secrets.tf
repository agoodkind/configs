# This file selects credentials that vp6670 uses for deployment and host services.

locals {
  proxmox_host_token_path    = "proxmox_collingwood_vp6670_1/opentofu-host-token"
  proxmox_acme_token_path    = "proxmox_collingwood_vp6670_1/opentofu-acme-token"
  proxmox_sriov_token_path   = "proxmox_collingwood_vp6670_1/opentofu-sriov-token"
  proxmox_access_token_path  = "proxmox_collingwood_vp6670_1/access-api-token"
  acme_cloudflare_token_path = "proxmox_collingwood_vp6670_1/acme-cloudflare-token"
  deployment_ssh_key_path    = "proxmox_collingwood_vp6670_1/deployment-ssh-mldsa44-ed25519"
  cloudflared_token_path     = "proxmox_collingwood_vp6670_1/cloudflared-tunnel-token"
  smtp2go_api_key_path       = "smtp2go_shared/api-key"
}

ephemeral "vault_kv_secret_v2" "proxmox_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_host_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_acme_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_acme_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_sriov_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_sriov_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_access_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_access_token_path
}

ephemeral "vault_kv_secret_v2" "acme_cloudflare_token" {
  mount = local.secrets_kv_mount
  name  = local.acme_cloudflare_token_path
}

ephemeral "vault_kv_secret_v2" "deployment_ssh_key" {
  mount = local.secrets_kv_mount
  name  = local.deployment_ssh_key_path
}

ephemeral "vault_kv_secret_v2" "smtp2go_api_key" {
  mount = local.secrets_kv_mount
  name  = local.smtp2go_api_key_path
}

ephemeral "vault_kv_secret_v2" "cloudflared_tunnel_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflared_token_path
}
