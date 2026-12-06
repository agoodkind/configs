variable "workspace" {
  type  = string
  const = true
}
locals {
  inventory = yamldecode(file("${path.module}/../../inventory.yaml"))
}
module "configuration" {
  source    = contains(concat(["${local.inventory.host.name}/host"], keys(local.inventory.containers), keys(local.inventory.vms)), var.workspace) ? "./inventory" : "../../modules/configuration/workspace"
  workspace = var.workspace
}
output "lock_targets" { value = module.configuration.value.lock_targets }

output "guest_references" {
  value = {
    source   = "${module.configuration.source_directory}/main.tf"
    declared = module.configuration.value.managed_guests
    services = { for key, service in module.configuration.value.service_mapping : key => {
      node = try(service.node, null), vmid = try(service.vmid, null), hostname = try(service.hostname, null)
    } if can(service.node) || can(service.vmid) }
    locks        = try(module.configuration.value.guest_locks, [])
    static_locks = try(module.configuration.value.static_guest_locks, {})
    keyed_locks  = try(module.configuration.value.keyed_guest_locks, {})
  }
}
