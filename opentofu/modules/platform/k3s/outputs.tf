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

output "maintenance_critical_resources" {
  description = "Runtime-critical K3s systemd units owned by modules/platform/k3s."
  value       = true

  depends_on = [
    pveguest_systemd_unit.server,
    pveguest_systemd_unit.agent,
    pveguest_systemd_unit.agent_disable_server,
  ]
}
