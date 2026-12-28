# This file defines a shared SSO administrator group name that infrastructure workspaces consume for role-based authorization.

locals {
  admin_group = "infra-admins@goodkind.io"
}

output "admin_group" {
  value = local.admin_group
}
