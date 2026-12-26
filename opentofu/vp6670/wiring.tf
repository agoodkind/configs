# This file wires shared contracts, host inventory, hardware mappings, and overlay modules for vp6670.

module "contracts" {
  source = "../modules/contracts/global"
}

module "host_inventory" {
  source = "../hosts/vp6670/host"
}

module "inventory" {
  source = "../hosts/vp6670/guests"
}

module "vault_proxmox_vp6670" {
  source = "../modules/contracts/vaults/proxmox_vp6670"
}

module "vault_smtp2go_shared" {
  source = "../modules/contracts/vaults/smtp2go_shared"
}

module "overlay" {
  source = "../modules/overlay"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host         = local.host.management_fqdn
  remote_host      = local.host.management_fqdn
  ssh_private_key  = ephemeral.onepassword_item.deployment_ssh_key.password
  remote_file_auth = local.remote_file_auth
  automation_user  = module.contracts.shared_vars.proxmox_api_user
  acme_account     = local.acme_account
  acme_plugin      = local.acme_plugin
}

module "network_access" {
  source = "../modules/proxmox/network-access"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host         = local.host.management_fqdn
  ssh_private_key  = ephemeral.onepassword_item.deployment_ssh_key.password
  remote_file_auth = local.remote_file_auth
  automation_user  = module.contracts.shared_vars.proxmox_api_user
  ethernet_interfaces = {
    (local.host.name) = [local.host.management_interface, local.host.guest_port]
  }
  dns_node = local.host.name

  depends_on = [module.overlay]
}

module "overlay_sriov" {
  source = "../modules/overlay/sriov"

  providers = {
    proxmox = proxmox.access
  }

  automation_user = module.contracts.shared_vars.proxmox_api_user

  depends_on = [module.overlay]
}

module "overlay_hostnic" {
  source = "../modules/overlay/hostnic"

  providers = {
    proxmox = proxmox.access
  }

  automation_user = module.contracts.shared_vars.proxmox_api_user
  vmids           = local.inventory.lxc_links.vmids
  links           = local.inventory.lxc_links.links
  retained_roles  = local.hostnic_retained_roles

  depends_on = [module.overlay]
}

module "vf_mapping" {
  source   = "../modules/proxmox/vf-mapping"
  for_each = local.qemu_vf_mappings

  node = each.value.node
  name = each.value.name
  pci  = each.value.pci
}

module "scheduled_reboot" {
  source = "../modules/scheduled-reboot"

  schedule = local.reboot_schedule
}

locals {
  node_roles = toset(concat(local.node_retained_roles, [proxmox_virtual_environment_role.access_network.role_id]))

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

  vm_data_disks_by_vmid = {
    for guest in values(local.inventory.qemu) :
    guest.vmid => {
      for disk in local.vm_data_disks :
      disk.interface => disk
      if disk.vmid == guest.vmid
    }
  }
}
