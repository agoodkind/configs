# This file selects credentials that vp6670-infra uses for Proxmox API access and guest mail relay configuration.

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = "api-token"
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.vault_proxmox_vp6670.id
  title = "deployment-ssh-p384"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.vault_smtp2go_shared.id
  title = "api-key"
}
