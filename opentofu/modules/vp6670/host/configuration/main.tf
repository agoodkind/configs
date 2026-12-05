module "host" { source = "../../../configuration/hosts/vp6670" }

locals {
  lock_addresses = [
    # Keep lock targets for both addresses until the state moves complete.
    "module.overlay[\"vault\"]",
    "module.overlay",
    "proxmox_acme_account.vault",
    "proxmox_acme_account.host",
    "proxmox_acme_certificate.vault",
    "proxmox_acme_certificate.host",
    "proxmox_acme_dns_plugin.vault",
    "proxmox_acme_dns_plugin.host",
    "proxmox_storage_directory.local",
    "proxmox_virtual_environment_dns.vault",
    "proxmox_virtual_environment_dns.host",
    "pveguest_host_kernel_modules.vault",
    "pveguest_host_kernel_modules.host",
    "terraform_data",
    "proxmox_network_applier",
    "linux_sysctl",
    "linux_file",
    "linux_file_line",
    "linux_hostname",
    "linux_sed",
    "linux_systemd_unit",
    "module.unattended_upgrades",
    "module.mail",
    "module.smtp2go",
  ]
}

output "host" { value = module.host }
output "service_mapping" { value = { vp6670_hypervisor = module.host.identity } }

output "lock_targets" {
  value = {
    node_hosts     = { (module.host.node.key) = module.host.node.key }
    module_hosts   = { for address in local.lock_addresses : address => module.host.node.key }
    lock_endpoints = { (module.host.node.key) = module.host.lock_endpoint }
  }
}

output "managed_guests" { value = {} }
