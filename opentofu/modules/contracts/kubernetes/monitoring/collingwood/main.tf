# This file defines Collingwood monitoring K3s cluster identity, API endpoint, and public CA certificate that monitoring workspaces use to connect to Collingwood monitoring K3s.

variable "vmnet_domain" {
  type = string
}

output "cluster_name" {
  value = "monitoring-collingwood"
}

output "api_endpoint" {
  value = "https://monitoring-k8s.${var.vmnet_domain}:6443"
}

output "cluster_ca_certificate" {
  value = file("${path.module}/server-ca.crt")
}
