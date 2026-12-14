# This file defines Terrakube domain, endpoint hostnames, and tunnel identity that Terrakube and Cloudflare workspaces share.

variable "root_domain" {
  type = string
}

locals {
  domain = "tf.infra.${var.root_domain}"
}

output "domain" {
  value = local.domain
}

output "api_hostname" {
  value = "api.${local.domain}"
}

output "dashboard_hostname" {
  value = "dashboard.${local.domain}"
}

output "hooks_hostname" {
  value = "hooks.${local.domain}"
}

output "registry_hostname" {
  value = "registry.${local.domain}"
}

output "tunnel_name" {
  value = "terrakube"
}

output "k3s_cluster_ca_certificate" {
  value = file("${path.module}/server-ca.crt")
}
