# This file wires shared contracts, host inventory, hardware mappings, and overlay modules for vp6670.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "host_inventory" {
  source = "../../../hosts/collingwood/vp6670/host"
}

module "inventory" {
  source = "../../../hosts/collingwood/vp6670/guests"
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
    (local.host.name) = concat([local.host.management_interface], local.host.guest_ports)
  }
  dns_node = local.host.name

  depends_on = [module.overlay]
}

module "overlay_sriov" {
  source = "../../../modules/overlay/sriov"

  providers = {
    proxmox = proxmox.access
  }

  depends_on = [module.overlay]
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
}

module "syslog_forwarder" {
  source = "../../../modules/syslog-forwarder"

  host_name = local.host.name
}

module "otel_host" {
  source = "../../../modules/otel-host"

  host_name = local.host.name
  site      = local.otel_host_site

  depends_on = [linux_file_line.hosts]
}

module "vf_mapping" {
  source   = "../../../modules/proxmox/vf-mapping"
  for_each = local.qemu_vf_mappings

  providers = {
    proxmox = proxmox.sriov
  }

  node = each.value.node
  name = each.value.name
  pci  = each.value.pci
}

module "guest_mail" {
  source   = "../../../modules/guest-mail"
  for_each = local.inventory.qemu

  node = local.host.name
  vmid = each.value.vmid
  kind = each.value.kind

  mail_relay = {
    username         = each.value.mail_username
    host             = module.contracts.shared_vars.smtp_host
    port             = tonumber(module.contracts.shared_vars.smtp_port)
    from             = each.value.mail_from
    password_version = local.guest_password_version
  }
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
  secrets_kv_mount         = module.secrets_contracts.kv_mount
  vault_role_id            = trimspace(var.vault_role_id)
  vault_secret_id          = trimspace(var.vault_secret_id)
  api_token                = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
  acme_api_token           = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_acme_api_token.data.value))
  sriov_api_token          = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_sriov_api_token.data.value))
  proxmox_access_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_access_api_token.data.value))
  acme_cloudflare_token    = trimspace(tostring(ephemeral.vault_kv_secret_v2.acme_cloudflare_token.data.value))
  deployment_ssh_key       = trimspace(tostring(ephemeral.vault_kv_secret_v2.deployment_ssh_key.data.value))
  smtp2go_api_key          = trimspace(tostring(ephemeral.vault_kv_secret_v2.smtp2go_api_key.data.value))
  cloudflared_tunnel_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflared_tunnel_token.data.value))

  guest_vf_pci = {
    for guest_name, vf in pveguest_host_sriov_vf.guest :
    guest_name => vf.pci
  }

  qemu_vf_mappings = {
    for guest_name, guest in local.inventory.qemu :
    guest_name => {
      node = guest.node
      name = guest.name
      pci  = lookup(local.guest_vf_pci, guest_name, local.lookup_default)
    }
  }
}
