# This file wires shared modules and external cloudflared files that poweredge/host uses to configure PowerEdge hypervisor.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vault_proxmox_xr11" {
  source = "../../modules/contracts/vaults/proxmox_xr11"
}

module "vault_smtp2go_shared" {
  source = "../../modules/contracts/vaults/smtp2go_shared"
}

module "poweredge_hypervisor" {
  source = "../../modules/poweredge/services/poweredge_hypervisor"
}

module "overlay" {
  source   = "../../modules/overlay"
  for_each = local.overlay_hosts

  providers = {
    proxmox = proxmox.access
  }

  ssh_host        = each.value.ssh_host
  remote_host     = each.value.remote_host
  ssh_private_key = data.onepassword_item.deployment_ssh_key.private_key_openssh
  automation_user = local.shared_vars.proxmox_api_user
  acme_account    = local.acme_account
  acme_plugin     = local.acme_plugin
}

module "overlay_grub" {
  source   = "../../modules/overlay/grub"
  for_each = local.overlay_hosts

  ssh_host              = each.value.ssh_host
  remote_host           = each.value.remote_host
  ssh_private_key       = data.onepassword_item.deployment_ssh_key.private_key_openssh
  cmdline_linux_default = each.value.grub_cmdline_linux_default
}

module "unattended_upgrades" {
  source = "../../modules/unattended-upgrades"

  mail_to = local.unattended_upgrades_mail_to
}

module "mail" {
  source = "../../modules/mail"

  release_tag     = local.send_email_release_tag
  sha256          = local.send_email_sha256
  local_recipient = local.mail_local_recipient

  depends_on = [linux_file_line.hosts]
}

module "smtp2go" {
  source = "../../modules/smtp2go"

  api_key = data.onepassword_item.smtp2go_api_key.password
}

locals {
  shared_vars                    = module.contracts.shared_vars
  host                           = module.poweredge_hypervisor.value
  proxmox_token_principal        = module.contracts.proxmox_token_principal
  proxmox_access_token_principal = module.contracts.proxmox_access_token_principal
  cloudflared_repository         = file("${path.module}/../../modules/poweredge/cloudflared/cloudflared.list")
  cloudflared_service            = file("${path.module}/../../modules/poweredge/cloudflared/cloudflared.service")
}
