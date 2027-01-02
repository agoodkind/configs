# This file reads OpenBao credentials that r640 uses to authenticate with Proxmox, SSH, and SMTP2GO.

locals {
  proxmox_host_token_path    = "proxmox_collingwood_r640_1/opentofu-host-token"
  proxmox_acme_token_path    = "proxmox_collingwood_r640_1/opentofu-acme-token"
  proxmox_sriov_token_path   = "proxmox_collingwood_r640_1/opentofu-sriov-token"
  proxmox_access_token_path  = "proxmox_collingwood_r640_1/access-api-token"
  acme_cloudflare_token_path = "acme_collingwood_r640_1/dns-token"
  deployment_key_path        = "proxmox_collingwood_r640_1/deployment-ssh-mldsa44-ed25519"
  cloudflared_token_path     = "proxmox_collingwood_r640_1/cloudflared-tunnel-token"
  smtp2go_api_key_path       = "smtp2go_shared/api-key"
  token_separator            = "="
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
  name  = local.deployment_key_path
}

ephemeral "vault_kv_secret_v2" "smtp2go_api_key" {
  mount = local.secrets_kv_mount
  name  = local.smtp2go_api_key_path
}

ephemeral "vault_kv_secret_v2" "cloudflared_tunnel_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflared_token_path
}
