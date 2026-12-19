# This file defines global domain, Cloudflare account, and Proxmox automation settings that OpenTofu workspaces share.

locals {
  shared_vars = {
    proxmox_api_user         = "ansible@pam"
    proxmox_token_id         = "ansible-token"
    github_ssh_keys_user     = "agoodkind"
    login_dir                = "/root"
    guest_prep_revision      = "1"
    guest_prep_revision_file = "/var/lib/configs/guest-prep-revision"
    smtp_host                = "mail.smtp2go.com"
    smtp_port                = "587"
    smtp_from_domain         = "goodkind.io"
  }

  root_domain = "goodkind.io"

  cloudflare_zones = {
    goodkind_io = {
      domain = local.root_domain
      id     = "13ccc5ba064b1661495c0ec86511e9a7"
    }
    silver_flare_com = {
      domain = "silver-flare.com"
      id     = "de02872854ceebbe1d731e3aef200de2"
    }
  }

  cloudflare_account_id          = "ee7d7ca7d611ef8c2a07885e8362de0c"
  cloudflare_owner_email         = "alex@goodkind.io"
  proxmox_token_principal        = "${local.shared_vars.proxmox_api_user}!${local.shared_vars.proxmox_token_id}"
  proxmox_access_token_principal = "root@pam!opentofu-access"
}
