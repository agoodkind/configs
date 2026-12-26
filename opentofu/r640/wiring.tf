# This file wires shared contracts, host inventory, overlay modules, and mail modules for r640.

module "contracts" {
  source = "../modules/contracts/global"
}

module "host_inventory" {
  source = "../hosts/r640/host"
}

module "vault_proxmox_r640" {
  source = "../modules/contracts/vaults/proxmox_r640"
}

module "vault_smtp2go_shared" {
  source = "../modules/contracts/vaults/smtp2go_shared"
}

module "overlay" {
  source = "../modules/overlay"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host          = local.host.management_fqdn
  ssh_private_key   = ephemeral.onepassword_item.deployment_ssh_key.password
  automation_user   = local.automation_user
  automation_tokens = local.automation_tokens
  acme_account      = local.acme_account
  acme_plugin       = local.acme_plugin
}

module "network_access" {
  source = "../modules/proxmox/network-access"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host          = local.host.management_fqdn
  ssh_private_key   = ephemeral.onepassword_item.deployment_ssh_key.password
  automation_user   = local.automation_user
  automation_tokens = local.automation_tokens
  ethernet_interfaces = {
    (local.host.name) = [local.host.management_interface]
  }
  dns_node = local.host.name

  depends_on = [module.overlay]
}

module "overlay_grub" {
  source = "../modules/overlay/grub"

  ssh_host              = local.host.management_fqdn
  ssh_private_key       = ephemeral.onepassword_item.deployment_ssh_key.password
  cmdline_linux_default = local.grub_cmdline_linux_default
}

module "unattended_upgrades" {
  source = "../modules/unattended-upgrades"

  mail_to = local.unattended_upgrades_mail_to
}

module "mail" {
  source = "../modules/mail"

  release_tag     = local.send_email_release_tag
  sha256          = local.send_email_sha256
  local_recipient = local.mail_local_recipient

  depends_on = [linux_file_line.hosts]
}

module "smtp2go" {
  source = "../modules/smtp2go"

  api_key = data.onepassword_item.smtp2go_api_key.password
}

module "scheduled_reboot" {
  source = "../modules/scheduled-reboot"

  schedule = local.reboot_schedule
}

locals {
  host              = module.host_inventory
  automation_tokens = toset([local.automation_token_principal])
  api_token         = "${local.automation_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_api_token.password}"
  access_api_token  = "${module.contracts.proxmox_access_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_access_api_token.password}"
}
