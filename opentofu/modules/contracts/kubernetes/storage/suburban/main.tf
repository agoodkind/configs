# This file defines Suburban storage K3s cluster identity, API endpoint, and public CA certificate that storage workspaces use to connect to Suburban storage K3s.

variable "vmnet_domain" {
  type = string
}

output "cluster_name" {
  value = "storage-suburban"
}

output "api_endpoint" {
  value = "https://storage-k8s.${var.vmnet_domain}:6443"
}

output "cluster_ca_certificate" {
  value = file("${path.module}/server-ca.crt")
}
