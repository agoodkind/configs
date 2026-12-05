module "seaweedfs" { source = "../../../configuration/services/seaweedfs" }
locals {
  container_services = {
    seaweedfs = module.seaweedfs.value
  }
  service_mapping = merge(local.container_services, {
    vp6670_hypervisor = module.host.identity
  })
}
output "host" { value = module.host }
output "service_mapping" { value = local.service_mapping }
locals {
  lock_targets = {
    node_hosts = { (module.host.node.key) = module.host.node.key }
    module_hosts = {
      # Keep both lock targets until the SeaweedFS move is complete.
      "module.vault"     = module.host.node.key
      "module.seaweedfs" = module.host.node.key
    }
  }
}
module "host" { source = "../../../configuration/hosts/vp6670" }
output "lock_targets" { value = merge(local.lock_targets, { lock_endpoints = {
  (module.host.node.key) = module.host.lock_endpoint
} }) }

output "managed_guests" {
  value = { for key, guest in local.container_services : key => {
    node     = module.host.node.key
    vmid     = guest.vmid
    hostname = guest.hostname
  } }
}
