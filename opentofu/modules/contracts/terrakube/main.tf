# This file defines Terrakube domain, endpoint hostnames, and tunnel identity that Terrakube and Cloudflare workspaces share.

variable "root_domain" {
  type = string
}

locals {
  prod_domain = "tf.infra.${var.root_domain}"
}

output "prod" {
  value = {
    domain             = local.prod_domain
    dashboard_hostname = "dashboard.${local.prod_domain}"
    hooks_hostname     = "hooks.${local.prod_domain}"
    tunnel_name        = "terrakube-prod"
  }
}
