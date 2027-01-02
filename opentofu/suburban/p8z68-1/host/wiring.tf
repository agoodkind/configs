# This file wires shared modules and derived guest maps that p8z68 uses to configure Suburban hypervisor and QA guests.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "inventory" {
  source = "../../../hosts/suburban/p8z68"
}

module "site" {
  source      = "../../../sites/suburban"
  root_domain = module.contracts.root_domain
}

module "addressing" {
  source = "../../../modules/addressing/suburban"
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "overlay" {
  source   = "../../../modules/overlay"
  for_each = local.overlay_hosts

  providers = {
    proxmox = proxmox.access
  }

  ssh_host          = each.value.ssh_host
  ssh_private_key   = local.deployment_ssh_key
  host_network_node = module.inventory.host.proxmox_node
  acme_account      = local.acme_account
  acme_plugin       = local.acme_plugin
}

module "unattended_upgrades" {
  source = "../../../modules/unattended-upgrades"

  mail_to = local.unattended_upgrades_mail_to

  depends_on = [module.mail]
}

module "mail" {
  source = "../../../modules/mail"

  local_recipient = local.mail_local_recipient
  host_name       = module.inventory.host.name
  host_fqdn       = module.inventory.host.management_fqdn
  mail_domain     = module.inventory.host.domain
  smtp_host       = local.shared_vars.smtp_host
  smtp_port       = tonumber(local.shared_vars.smtp_port)
}

module "vm" {
  source   = "../../../modules/platform/cloud-vm"
  for_each = module.inventory.qemu

  providers = {
    proxmox = proxmox.suburban
    linux   = linux
  }

  guest = {
    node              = each.value.node
    node_name         = module.inventory.host.proxmox_node
    vmid              = each.value.vmid
    hostname          = each.value.hostname
    service_key       = each.value.name
    bridge            = each.value.bridge
    mac_address       = each.value.mac
    ipv4_cidr         = each.value.ipv4_cidr
    ipv4_gateway      = each.value.ipv4_gateway
    ipv6_cidr         = each.value.cidr
    ipv6_gateway      = each.value.gateway
    wait_for_ipv4     = each.value.wait_for_ipv4
    dns_servers       = each.value.dns_servers
    datastore_id      = each.value.datastore_id
    image_datastore   = module.inventory.host.image_datastore
    snippet_datastore = module.inventory.host.snippet_datastore
    pool_id           = each.value.pool
  }

  cloud_image           = local.vm_cloud_image
  shared_cloud_image_id = proxmox_download_file.debian.id
  network_data_file_id  = local.vm_network_data_file_id
  pci_mapping           = local.vm_pci_mapping
  tags                  = [each.value.kind]

  vm_capacity = {
    cores      = each.value.cores
    memory_mib = each.value.memory_mib
    disk_gib   = each.value.disk_gib
    data_disks = {
      for disk in local.vm_data_disks : disk.interface => disk if disk.vmid == each.value.vmid
    }
  }

  initialization = {
    public_keys     = local.guest_public_keys
    packages        = local.vm_packages
    filename_prefix = each.value.name
  }

  depends_on = [proxmox_sdn_applier.suburban]
}

module "base" {
  source   = "../../../modules/base"
  for_each = module.inventory.guests

  node = each.value.node
  vmid = each.value.vmid
  kind = each.value.kind
  name = each.key

  public_keys          = local.guest_public_keys
  authorized_key_lines = local.guest_authorized_key_lines
  restricted_key_lines = local.guest_restricted_key_lines
  ssh_ca_public_key    = module.sso_ssh.gateway_ssh_ca_public_key
  networkd_wait_online_enabled = one([
    for name in keys(module.inventory.lxc) : local.guest_networkd_wait_online_enabled if name == each.key
  ])
  timezone        = local.guest_timezone
  login_dir       = local.shared_vars.login_dir
  local_recipient = local.mail_local_recipient
  revision        = local.shared_vars.guest_prep_revision
  revision_file   = local.shared_vars.guest_prep_revision_file

  scripts_updater_activation_run           = local.scripts_updater_activation_run
  scripts_updater_randomized_delay_seconds = local.scripts_updater_randomized_delay_seconds

  depends_on = [proxmox_virtual_environment_container.guest, module.vm]
}

module "guest_mail" {
  source   = "../../../modules/guest-mail"
  for_each = module.inventory.guests

  node = each.value.node
  vmid = each.value.vmid
  kind = each.value.kind

  mail_relay = {
    username         = each.value.mail_username
    host             = local.shared_vars.smtp_host
    port             = tonumber(local.shared_vars.smtp_port)
    from             = each.value.mail_from
    password_version = local.mail_relay_password_version
  }

  depends_on = [module.base]
}

module "scheduled_reboot" {
  source = "../../../modules/scheduled-reboot"

  schedule = local.reboot_schedule
}

module "syslog_forwarder" {
  source = "../../../modules/syslog-forwarder"

  host_name = module.inventory.host.proxmox_node

  depends_on = [
    linux_file_line.hosts,
    linux_systemd_unit.tailscaled,
  ]
}

module "otel_host" {
  source = "../../../modules/otel-host"

  host_name = module.inventory.host.proxmox_node
  site      = local.otel_host_site

  depends_on = [
    linux_file_line.hosts,
    linux_systemd_unit.tailscaled,
  ]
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
  shared_vars                    = module.contracts.shared_vars
  proxmox_access_token_principal = module.contracts.proxmox_access_token_principal
  secrets_kv_mount               = module.secrets_contracts.kv_mount
  vault_role_id                  = trimspace(var.vault_role_id)
  vault_secret_id                = trimspace(var.vault_secret_id)
  proxmox_api_token              = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
  proxmox_acme_api_token         = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_acme_api_token.data.value))
  proxmox_access_api_token       = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_access_api_token.data.value))
  proxmox_acme_cloudflare_token  = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_acme_cloudflare_token.data.value))
  deployment_ssh_key             = trimspace(tostring(ephemeral.vault_kv_secret_v2.deployment_ssh_key.data.value))
  smtp2go_api_key                = trimspace(tostring(ephemeral.vault_kv_secret_v2.smtp2go_api_key.data.value))
  cloudflared_tunnel_token       = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflared_tunnel_token.data.value))

  node_dns_servers = [
    for index, server in module.inventory.host.dns_servers : server
    if index < local.node_dns_server_limit
  ]

  nftables_unit_triggers = {
    masquerade = pveguest_host_masquerade.guests.change_id
  }

  network_applier_triggers = {
    uplink          = pveguest_host_network_bridge.uplink.change_id
    dhcp            = pveguest_host_dhcp.uplink.change_id
    management_ipv4 = proxmox_network_linux_bridge.management.address
    management_ipv6 = proxmox_network_linux_bridge.management.address6
  }

  tayga_template_vars = {
    nat64_base      = module.addressing.networks.nat64.base
    nat64_ipv4_addr = cidrhost(module.addressing.networks.nat64.ipv4_link_cidr, local.tayga_ipv4_addr_host)
    nat64_ipv4_peer = cidrhost(module.addressing.networks.nat64.ipv4_link_cidr, local.tayga_ipv4_peer_host)
    nat64_ipv4_pool = module.addressing.networks.nat64.ipv4_pool_cidr
  }

  tailscale_apt_keyring_content = file(format(local.tailscale_path_join_format, path.module, local.tailscale_apt_keyring_file))
  tailscale_apt_source_content  = file(format(local.tailscale_path_join_format, path.module, local.tailscale_apt_source_file))
}
