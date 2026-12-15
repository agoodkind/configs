# This file wires shared modules and derived guest maps that suburban/host uses to configure Suburban hypervisor and QA guests.

module "contracts" {
  source = "../../modules/contracts"
}

module "inventory" {
  source = "../../hosts/suburban"
}

module "suburban_config" {
  source = "../../modules/configuration/hosts/suburban"
}

module "suburban_hypervisor" {
  source = "../../modules/configuration/services/suburban_hypervisor"
}

module "vmbr1_suburban" {
  source = "../../modules/configuration/services/vmbr1_suburban"
}

module "suburban" {
  source = "../../modules/suburban/host"

  providers = { proxmox = proxmox.suburban }

  service_mapping = local.suburban_service_mapping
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

module "unattended_upgrades" {
  source = "../../modules/unattended-upgrades"

  mail_to = local.unattended_upgrades_mail_to
}

module "mail" {
  source = "../../modules/mail"

  release_tag     = local.send_email_release_tag
  sha256          = local.send_email_sha256
  local_recipient = local.mail_local_recipient
}

module "smtp2go" {
  source = "../../modules/smtp2go"

  api_key = data.onepassword_item.smtp2go_api_key.password
}

locals {
  shared_vars                    = module.contracts.shared_vars
  suburban_hypervisor            = module.suburban_hypervisor.value
  vmbr1_suburban                 = module.vmbr1_suburban.value
  proxmox_token_principal        = module.contracts.proxmox_token_principal
  proxmox_access_token_principal = module.contracts.proxmox_access_token_principal
  managed_guests = {
    for name, guest in module.inventory.guests : name => guest
    if !contains(local.excluded_guest_names, name)
  }
  managed_lxc = {
    for name, guest in module.inventory.lxc : name => guest
    if !contains(local.excluded_guest_names, name)
  }
  managed_qemu = {
    for name, guest in module.inventory.qemu : name => guest
    if !contains(local.excluded_guest_names, name)
  }
  guest_ipv4_cidrs = {
    for name, guest in local.managed_guests : name => "${cidrhost(module.inventory.host.guest_ipv4_cidr, guest.vmid)}${local.cidr_separator}${split(local.cidr_separator, module.inventory.host.guest_ipv4_cidr)[local.cidr_prefix_index]}"
  }
}
