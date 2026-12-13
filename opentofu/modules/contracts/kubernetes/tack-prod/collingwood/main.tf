# This file defines Collingwood production Tack K3s cluster identity, API endpoint, and public CA certificate that Kubernetes and application workspaces use to connect to Collingwood production K3s.

variable "vmnet_domain" {
  type = string
}

output "cluster_name" {
  value = "tack-prod-collingwood"
}

output "api_endpoint" {
  value = "https://k8s.tack-prod.${var.vmnet_domain}:6443"
}

output "cluster_ca_certificate" {
  value = file("${path.module}/server-ca.crt")
}
