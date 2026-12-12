# This file defines Collingwood K3s cluster identity, API endpoint, and public CA certificate that Kubernetes and application workspaces use to connect to Collingwood K3s.

variable "vmnet_domain" {
  type = string
}

output "cluster_name" {
  value = "collingwood"
}

output "api_endpoint" {
  value = "https://tack-k3s-1.${var.vmnet_domain}:6443"
}

output "cluster_ca_certificate" {
  value = file("${path.module}/server-ca.crt")
}
