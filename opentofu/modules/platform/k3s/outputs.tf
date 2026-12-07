output "servers" {
  description = "K3s servers managed by this cluster."
  value       = var.servers
}

output "cluster" {
  description = "Nonsecret cluster endpoint, network, version, and configuration identity."
  value = {
    endpoint             = local.initial_endpoint
    pod_cidr             = var.cluster_network.pod_cidr
    service_cidr         = var.cluster_network.service_cidr
    ip_family_policy     = "SingleStack"
    ip_families          = ["IPv6"]
    k3s_version          = var.k3s_artifact.version
    configuration_sha256 = sha256(yamlencode(local.cluster_configurations))
  }
}
