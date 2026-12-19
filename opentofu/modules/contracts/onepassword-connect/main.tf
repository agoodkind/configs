# This file defines 1Password Connect hostname and tunnel constants that Cloudflare and Connect workspaces share.

variable "root_domain" {
  type = string
}

locals {
  subdomain       = "1password.infra"
  hostname_format = "%s.%s"
  tunnel_name     = "onepassword-connect"
}

output "hostname" {
  value = local.hostname
}

output "tunnel_name" {
  value = local.tunnel_name
}
