# This file selects credentials that vp6670 uses for deployment and host services.

locals {
  remote_file_auth = {
    private_key_env_var = "DEPLOYMENT_SSH_PRIVATE_KEY"
  }
}

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = "api-token"
}

ephemeral "onepassword_item" "proxmox_access_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = "access-api-token"
}

ephemeral "onepassword_item" "acme_cloudflare_token" {
  vault = module.vault_proxmox_vp6670.id
  title = "acme-cloudflare-token"
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.vault_proxmox_vp6670.id
  title = "deployment-ssh-p384"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.vault_smtp2go_shared.id
  title = "api-key"
}
