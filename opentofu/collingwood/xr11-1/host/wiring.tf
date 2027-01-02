# This file wires shared contracts, host inventory, overlay modules, and mail modules for xr11.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "host_inventory" {
  source = "../../../hosts/collingwood/xr11/host"
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "overlay" {
  source = "../../../modules/overlay"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host        = local.host.management_fqdn
  ssh_private_key = local.deployment_ssh_key
  acme_account    = local.acme_account
  acme_plugin     = local.acme_plugin
}

module "network_access" {
  source = "../../../modules/proxmox/network-access"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host        = local.host.management_fqdn
  ssh_private_key = local.deployment_ssh_key
  ethernet_interfaces = {
    (local.host.name) = [local.host.management_interface]
  }
  dns_node = local.host.name

  depends_on = [module.overlay]
}

module "overlay_grub" {
  source = "../../../modules/overlay/grub"

  ssh_host              = local.host.management_fqdn
  ssh_private_key       = local.deployment_ssh_key
  cmdline_linux_default = local.grub_cmdline_linux_default
}

module "unattended_upgrades" {
  source = "../../../modules/unattended-upgrades"

  mail_to = local.unattended_upgrades_mail_to

  depends_on = [module.mail]
}

module "mail" {
  source = "../../../modules/mail"

  local_recipient = local.mail_local_recipient
  host_name       = local.host.name
  host_fqdn       = local.host.management_fqdn
  mail_domain     = local.host.domain
  smtp_host       = module.contracts.shared_vars.smtp_host
  smtp_port       = tonumber(module.contracts.shared_vars.smtp_port)

  depends_on = [linux_file_line.hosts]
}

module "scheduled_reboot" {
  source = "../../../modules/scheduled-reboot"

  schedule = local.reboot_schedule
}

module "syslog_forwarder" {
  source = "../../../modules/syslog-forwarder"

  host_name = local.host.name

  depends_on = [linux_file_line.hosts]
}

module "otel_host" {
  source = "../../../modules/otel-host"

  host_name = local.host.name
  site      = local.otel_host_site

  depends_on = [linux_file_line.hosts]
}

module "sso_ssh" {
  source = "../../../modules/contracts/sso-ssh"
}

module "sso_host" {
  source = "../../../modules/proxmox/sso-host"

  tunnel_token      = local.cloudflared_tunnel_token
  ssh_ca_public_key = module.sso_ssh.gateway_ssh_ca_public_key

  depends_on = [linux_file_line.hosts]
}

locals {
  host                     = module.host_inventory
  secrets_kv_mount         = module.secrets_contracts.kv_mount
  vault_role_id            = trimspace(var.vault_role_id)
  vault_secret_id          = trimspace(var.vault_secret_id)
  api_token                = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
  acme_api_token           = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_acme_api_token.data.value))
  access_api_token         = "${module.contracts.proxmox_access_token_principal}${local.token_separator}${trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_access_api_token.data.value))}"
  acme_cloudflare_token    = trimspace(tostring(ephemeral.vault_kv_secret_v2.acme_cloudflare_token.data.value))
  deployment_ssh_key       = trimspace(tostring(ephemeral.vault_kv_secret_v2.deployment_ssh_key.data.value))
  smtp2go_api_key          = trimspace(tostring(ephemeral.vault_kv_secret_v2.smtp2go_api_key.data.value))
  cloudflared_tunnel_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflared_tunnel_token.data.value))
}
