# Define guest identity and private addresses for Terrakube provisioning.

module "host" { source = "../../../configuration/hosts/vault" }
module "hypervisor" { source = "../../../configuration/services/vault_hypervisor" }

locals {
  guest = {
    node              = module.host.node.key
    node_name         = module.host.node.name
    vmid              = 126
    service_key       = "terrakube"
    hostname          = "terrakube.vault.goodkind.io"
    ipv6_cidr         = "3d06:bad:b01::126/64"
    datastore_id      = module.host.guest.datastore_id
    image_datastore   = module.host.guest.image_datastore
    snippet_datastore = module.host.guest.snippet_datastore
    dns_servers       = [for address in module.host.guest.dns_servers : address if strcontains(address, ":")]
  }
  identity = {
    node     = local.guest.node
    vmid     = local.guest.vmid
    hostname = local.guest.hostname
  }
  dashboard = {
    hostname = "dashboard.tf.infra.goodkind.io"
    ipv6     = "fd42:7466:3::126"
  }
}

output "guest" { value = local.guest }
output "dashboard" { value = local.dashboard }
output "vf" { value = { interface = module.host.guest_pf, index = 3 } }
output "hypervisor" { value = module.hypervisor.value }

output "cluster_network" {
  value = {
    pod_cidr     = "fd42:7466:1::/56"
    service_cidr = "fd42:7466:2::/112"
    dns_address  = "fd42:7466:2::a"
  }
}

output "managed_guests" { value = { terrakube = local.identity } }
output "service_mapping" {
  value = { terrakube = local.identity, vault_hypervisor = module.hypervisor.value }
}

output "lock_targets" {
  value = {
    node_hosts = { (local.guest.node) = local.guest.node }
    module_hosts = { for owner in [
      "module.vm", "module.k3s", "proxmox_hardware_mapping_pci",
      "proxmox_virtual_environment_file", "pveguest_download", "pveguest_file",
    ] : owner => local.guest.node }
    lock_endpoints = { (local.guest.node) = module.host.lock_endpoint }
  }
}
