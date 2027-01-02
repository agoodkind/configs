# This file wires shared contracts, host inventory, guest modules, overlay modules, and mail modules for r640.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "host_inventory" {
  source = "../../../hosts/collingwood/r640/host"
}

module "inventory" {
  source = "../../../hosts/collingwood/r640/guests"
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

  ssh_host          = local.host.management_fqdn
  ssh_private_key   = local.deployment_ssh_key
  automation_user   = local.automation_user
  automation_tokens = local.automation_tokens
  acme_account      = local.acme_account
  acme_plugin       = local.acme_plugin
}

module "network_access" {
  source = "../../../modules/proxmox/network-access"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host          = local.host.management_fqdn
  ssh_private_key   = local.deployment_ssh_key
  automation_user   = local.automation_user
  automation_tokens = local.automation_tokens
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
  smtp_host       = local.shared_vars.smtp_host
  smtp_port       = tonumber(local.shared_vars.smtp_port)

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

module "vm" {
  source   = "../../../modules/platform/cloud-vm"
  for_each = local.inventory.qemu

  guest = {
    node              = local.host.name
    node_name         = local.host.name
    vmid              = each.value.vmid
    hostname          = each.value.hostname
    service_key       = each.value.name
    mac_address       = each.value.mac
    wait_for_ipv4     = each.value.wait_for_ipv4
    dns_servers       = each.value.dns_servers
    datastore_id      = each.value.datastore_id
    image_datastore   = local.guest_host.image_datastore
    snippet_datastore = local.guest_host.snippet_datastore
    pool_id           = each.value.pool
  }
  cloud_image           = local.vm_cloud_image
  shared_cloud_image_id = proxmox_download_file.debian.id
  network_data_file_id  = lookup(local.vm_network_file_ids, each.key, local.lookup_default)
  pci_mapping           = lookup(local.vf_mapping_names, each.key, local.lookup_default)
  tags                  = [each.value.kind]
  vm_capacity = {
    cores      = each.value.cores
    memory_mib = each.value.memory_mib
    disk_gib   = each.value.disk_gib
    data_disks = lookup(local.vm_data_disks_by_vmid, each.value.vmid, local.empty_data_disks)
  }
  initialization = {
    public_keys     = local.guest_public_keys
    packages        = local.vm_packages
    filename_prefix = each.value.name
  }

  depends_on = [linux_file.vm_network, proxmox_storage_directory.local, proxmox_storage_zfspool.tier]
}

module "base" {
  source   = "../../../modules/base"
  for_each = local.inventory.guests

  node = local.host.name
  vmid = each.value.vmid
  kind = each.value.kind
  name = each.key

  public_keys          = local.guest_public_keys
  authorized_key_lines = local.guest_authorized_key_lines
  restricted_key_lines = local.guest_restricted_key_lines
  ssh_ca_public_key    = module.sso_ssh.gateway_ssh_ca_public_key
  networkd_wait_online_enabled = one([
    for name in keys(local.inventory.lxc) : local.guest_networkd_wait_online_enabled if name == each.key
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
  for_each = local.inventory.guests

  node = local.host.name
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
  inventory                = module.inventory
  guest_host               = module.inventory.host
  shared_vars              = module.contracts.shared_vars
  automation_tokens        = toset([local.automation_token_principal])
  secrets_kv_mount         = module.secrets_contracts.kv_mount
  vault_role_id            = trimspace(var.vault_role_id)
  vault_secret_id          = trimspace(var.vault_secret_id)
  api_token                = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
  sriov_api_token          = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_sriov_api_token.data.value))
  access_api_token         = "${module.contracts.proxmox_access_token_principal}${local.token_separator}${trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_access_api_token.data.value))}"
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

  vm_network_file_ids = {
    for guest_name, guest in local.inventory.qemu :
    guest_name => format(local.vm_snippet_id_format, local.guest_host.snippet_datastore, guest.network_snippet)
  }

  vf_mapping_names = {
    for guest_name, mapping in module.vf_mapping :
    guest_name => mapping.name
  }

  vm_data_disks_by_vmid = {
    for guest in values(local.inventory.qemu) :
    guest.vmid => {
      for disk in local.vm_data_disks :
      disk.interface => disk
      if disk.vmid == guest.vmid
    }
  }
}
