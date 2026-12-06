variable "workspace" {
  type = string
}

locals {
  inventory = yamldecode(file("${path.module}/../../../inventory.yaml"))
}

output "value" {
  value = {
    lock_targets = {
      node_hosts = { (local.inventory.host.name) = local.inventory.host.name }
      module_hosts = { for address in [
        "linux_file_line",
        "linux_hostname",
        "linux_sysctl",
        "module.mail",
        "module.overlay",
        "module.smtp2go",
        "module.unattended_upgrades",
        "module.vm",
        "proxmox_acme_account",
        "proxmox_acme_certificate",
        "proxmox_acme_dns_plugin",
        "proxmox_download_file",
        "proxmox_hardware_mapping_pci",
        "proxmox_network_applier",
        "proxmox_storage_directory",
        "proxmox_storage_lvmthin",
        "proxmox_virtual_environment_container",
        "proxmox_virtual_environment_dns",
      ] : address => local.inventory.host.name }
      lock_endpoints = { (local.inventory.host.name) = {
        user    = "root"
        address = join(".", [local.inventory.host.endpoint, local.inventory.host.name, local.inventory.host.network, local.inventory.site, local.inventory.domain])
      } }
    }
    managed_guests = { for name, guest in merge(lookup(local.inventory.containers, var.workspace, {}), lookup(local.inventory.vms, var.workspace, {})) : name => {
      node     = local.inventory.host.name
      vmid     = guest.vmid
      hostname = join(".", [name, local.inventory.host.guest_network, local.inventory.site, local.inventory.domain])
    } }
    service_mapping = {}
    guest_locks     = []
  }
}

output "source_directory" { value = abspath(path.module) }
