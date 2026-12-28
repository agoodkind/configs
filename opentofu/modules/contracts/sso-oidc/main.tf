# This file defines a Cloudflare Access OIDC administrator group claim name that OIDC-authenticated services use for role-based authorization.

locals {
  admin_group = "Infrastructure Administrators"
}

output "admin_group" {
  value = local.admin_group
}
