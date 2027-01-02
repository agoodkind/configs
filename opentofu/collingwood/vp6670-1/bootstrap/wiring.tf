# This file wires contracts, host inventory, PCI mappings, virtual machine modules, and base guest modules for vp6670-infra.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "host_inventory" {
  source = "../../../hosts/collingwood/vp6670/host"
}

module "inventory" {
  source = "../../../hosts/collingwood/vp6670/infra-guests"
}

module "sso_ssh" {
  source = "../../../modules/contracts/sso-ssh"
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
    datastore_id      = local.vm_datastore_id
    image_datastore   = local.vm_image_datastore
    snippet_datastore = local.vm_snippet_datastore
    pool_id           = each.value.pool
  }
  cloud_image           = local.vm_cloud_image
  shared_cloud_image_id = local.shared_cloud_image_id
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
    public_keys     = local.vm_public_keys
    packages        = local.vm_packages
    filename_prefix = each.value.name
  }

  depends_on = [linux_file.vm_network]
}

module "base" {
  source   = "../../../modules/base"
  for_each = local.inventory.guests

  node = local.host.name
  vmid = each.value.vmid
  kind = each.value.kind
  name = each.key

  public_keys                  = local.base_public_keys
  authorized_key_lines         = local.base_authorized_keys
  restricted_key_lines         = local.base_restricted_keys
  ssh_ca_public_key            = module.sso_ssh.gateway_ssh_ca_public_key
  networkd_wait_online_enabled = local.base_wait_online
  timezone                     = local.base_timezone
  login_dir                    = module.contracts.shared_vars.login_dir
  local_recipient              = local.base_mail_local_recipient
  revision                     = module.contracts.shared_vars.guest_prep_revision
  revision_file                = module.contracts.shared_vars.guest_prep_revision_file

  scripts_updater_activation_run           = local.base_updater_run
  scripts_updater_randomized_delay_seconds = local.base_updater_delay

  depends_on = [pveguest_network_interface.vm_eth0, module.vm]
}

module "guest_mail" {
  source   = "../../../modules/guest-mail"
  for_each = local.inventory.guests

  node = local.host.name
  vmid = each.value.vmid
  kind = each.value.kind

  mail_relay = {
    username         = each.value.mail_username
    host             = module.contracts.shared_vars.smtp_host
    port             = tonumber(module.contracts.shared_vars.smtp_port)
    from             = each.value.mail_from
    password_version = local.base_password_version
  }

  depends_on = [module.base]
}

locals {
  inventory          = module.inventory
  host               = module.host_inventory
  api_token          = trimspace(var.proxmox_api_token)
  sriov_api_token    = trimspace(var.proxmox_sriov_api_token)
  deployment_ssh_key = var.deployment_ssh_key
  smtp2go_api_key    = trimspace(var.smtp2go_api_key)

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
    guest_name => format(local.vm_snippet_id_format, local.vm_snippet_datastore, guest.network_snippet)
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
