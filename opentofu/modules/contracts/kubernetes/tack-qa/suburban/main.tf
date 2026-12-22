# This file defines Suburban QA Tack K3s cluster identity, API endpoint, and public CA certificate that Kubernetes and application workspaces use to connect to Suburban QA K3s.

variable "vmnet_domain" {
  type = string
}

output "cluster_name" {
  value = "tack-qa-suburban"
}

output "api_endpoint" {
  value = "https://k8s.qa.tack.${var.vmnet_domain}:6443"
}

output "cluster_ca_certificate" {
  value = file("${path.module}/server-ca.crt")
}
