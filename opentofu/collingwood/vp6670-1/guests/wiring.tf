# Workload VMs use existing host mappings and startup files without host access.
module "contracts" {
  source = "../../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "inventory" {
  source = "../../../hosts/collingwood/vp6670/guests"
}

locals {
  host      = module.inventory.host
  api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.guest_token.data.value))
  workload_guests = {
    for name in keys(local.capacity) : name => lookup(module.inventory.qemu, name, local.missing_guest)
  }
  guests = {
    for name, guest in local.workload_guests : name => merge(guest, {
      capacity = {
        cores      = lookup(lookup(local.capacity, name, local.missing_guest), local.cores_key, guest.cores)
        memory_mib = lookup(lookup(local.capacity, name, local.missing_guest), local.memory_key, guest.memory_mib)
        disk_gib   = lookup(lookup(local.capacity, name, local.missing_guest), local.disk_key, guest.disk_gib)
      }
      data_disks   = { for disk in local.vm_data_disks : disk.interface => disk if disk.vmid == guest.vmid }
      user_data    = format(local.user_data_format, name, guest.vmid)
      network_data = format(local.network_data_format, guest.network_snippet)
    })
  }
}

module "base" {
  source   = "../../../modules/base"
  for_each = local.guests

  node = local.host.name
  vmid = lookup(pveguest_network_interface.vm_eth0, each.key, local.missing_guest).vmid
  kind = each.value.kind
  name = each.key

  public_keys                  = local.guest_public_keys
  authorized_key_lines         = local.guest_authorized_keys
  restricted_key_lines         = local.guest_restricted_keys
  ssh_ca_public_key            = module.sso_ssh.gateway_ssh_ca_public_key
  networkd_wait_online_enabled = local.guest_wait_online_default
  timezone                     = local.guest_timezone
  login_dir                    = module.contracts.shared_vars.login_dir
  local_recipient              = local.mail_local_recipient
  revision                     = module.contracts.shared_vars.guest_prep_revision
  revision_file                = module.contracts.shared_vars.guest_prep_revision_file

  scripts_updater_activation_run           = local.guest_updater_run
  scripts_updater_randomized_delay_seconds = local.guest_updater_delay
}

module "sso_ssh" {
  source = "../../../modules/contracts/sso-ssh"
}
