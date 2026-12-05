# Share host inventory used to place Tack Kubernetes servers.

locals {
  k3s_hosts = { (var.placement_host) = module.vp6670_host.k3s_host }
}

output "k3s_hosts" { value = local.k3s_hosts }
