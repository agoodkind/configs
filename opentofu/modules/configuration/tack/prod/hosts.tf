# Export host inventory used to place Tack Kubernetes servers.

output "k3s_hosts" { value = { (var.placement_host) = module.vp6670_host.k3s_host } }
