# This file exports critical infrastructure VM resources that Terrakube OPA policies inspect to gate disruptive changes on vp6670-infra.

output "maintenance_critical_resources" {
  description = "Critical infrastructure virtual machine, network, and base setup resources on vp6670-infra."
  value = {
    maintenance_class = "host_or_vm"
    instance_prefixes = []
  }

  depends_on = [
    module.vm,
    module.vf_mapping,
    pveguest_host_sriov_vf.guest,
    pveguest_network_interface.vm_eth0,
    pveguest_systemd_unit.networkd_wait_online,
    module.base,
  ]
}
