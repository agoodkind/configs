output "vmid" {
  description = "Proxmox VM ID of the k3s server."
  value       = var.guest.vmid
}

output "node" {
  description = "Provider node key for guest management."
  value       = var.guest.node
}

output "hostname" {
  description = "DNS hostname of the k3s server."
  value       = var.guest.hostname
}

output "ipv6" {
  description = "Static IPv6 address of the VM and Kubernetes node."
  value       = var.guest.address
}

output "cluster" {
  description = "Nonsecret cluster endpoint, network, version, and configuration identity."
  value = {
    endpoint             = "https://[${var.guest.address}]:6443"
    pod_cidr             = var.cluster_network.pod_cidr
    service_cidr         = var.cluster_network.service_cidr
    ip_family_policy     = "SingleStack"
    ip_families          = ["IPv6"]
    k3s_version          = var.k3s_artifact.version
    configuration_sha256 = sha256(yamlencode(local.cluster_configuration))
  }
}
