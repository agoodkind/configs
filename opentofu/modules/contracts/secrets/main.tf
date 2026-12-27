# This file defines secrets service hostname, internal cluster URL, KV mount, and tunnel constants that Cloudflare, Terrakube, and secrets workspaces share.

variable "root_domain" {
  type = string
}

locals {
  subdomain       = "secrets.infra"
  hostname_format = "%s.%s"
  internal_url    = "http://secrets.secrets.svc.cluster.local:8200"
  kv_mount        = "secret"
  tunnel_name     = "secrets"
}

output "hostname" {
  value = local.hostname
}

output "internal_url" {
  value = local.internal_url
}

output "kv_mount" {
  value = local.kv_mount
}

output "tunnel_name" {
  value = local.tunnel_name
}
