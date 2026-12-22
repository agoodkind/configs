# This file defines Suburban QA Tack K3s cluster identity and API endpoint that Kubernetes and application workspaces use to connect to Suburban QA K3s.

variable "vmnet_domain" {
  type = string
}

output "cluster_name" {
  value = "tack-qa-suburban"
}

output "api_endpoint" {
  value = "https://k8s.tack-qa.${var.vmnet_domain}:6443"
}
