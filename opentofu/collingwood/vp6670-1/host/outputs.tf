# This file exports critical host resources that Terrakube OPA policies inspect to gate disruptive changes on vp6670.

output "maintenance_critical_resources" {
  description = "Critical host networking, sysctl, SR-IOV, identity, and storage resources on hypervisor vp6670."
  value = {
    maintenance_class = "host_or_vm"
    instance_prefixes = []
  }

  depends_on = [
    pveguest_host_network_interface.management,
    pveguest_host_network_interface.guest_port,
    linux_sysctl.host,
    linux_hostname.host,
    proxmox_virtual_environment_dns.host,
    pveguest_host_sriov.guests,
    proxmox_storage_directory.local,
  ]
}
