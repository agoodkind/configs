# Export VM identity and guest inputs for workload modules.

output "vmid" { value = module.vm.vmid }
output "node_name" { value = local.node_name }
output "cluster" { value = module.server.cluster }
output "guest" {
  value      = local.runtime_guest
  depends_on = [module.server]
}
