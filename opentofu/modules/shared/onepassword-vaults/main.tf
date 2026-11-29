terraform {
  required_version = ">= 1.11"
  required_providers {
    opadmin = {
      source  = "registry.opentofu.org/agoodkind/opadmin"
      version = ">= 0.1.0"
    }
  }
}

variable "scopes" {
  description = "Stable scope keys map to the host, environment, and concern for each vault."
  type = map(object({
    host        = string
    environment = string
    concern     = string
  }))
  nullable = false

  validation {
    condition     = alltrue([for key in keys(var.scopes) : trimspace(key) != ""])
    error_message = "Each scope must have a nonempty stable key."
  }

  validation {
    condition = alltrue([
      for scope in values(var.scopes) : alltrue([
        can(regex("^[a-z][a-z0-9-]*$", scope.host)),
        can(regex("^[a-z][a-z0-9-]*$", scope.environment)),
        can(regex("^[a-z][a-z0-9-]*$", scope.concern)),
      ])
    ])
    error_message = "Each scope must declare a host, environment, and concern that start with a lowercase letter and contain only lowercase letters, digits, or hyphens."
  }

  validation {
    condition     = length(distinct([for scope in values(var.scopes) : jsonencode(scope)])) == length(var.scopes)
    error_message = "Each host, environment, and concern combination must have one scope key."
  }
}

locals {
  vaults = {
    for key, scope in var.scopes : key => scope
    if alltrue([
      can(regex("^[a-z][a-z0-9-]*$", scope.host)),
      can(regex("^[a-z][a-z0-9-]*$", scope.environment)),
      can(regex("^[a-z][a-z0-9-]*$", scope.concern)),
    ])
  }
}

resource "opadmin_vault" "service" {
  for_each = local.vaults

  title               = each.value.host == "shared" ? "${each.value.concern}/${each.value.environment}" : "${each.value.host}/${each.value.environment}/${each.value.concern}"
  description         = "Credentials for ${each.value.concern} in ${each.value.environment} on ${each.value.host}."
  allow_admins_access = true
  force_destroy       = false

  lifecycle {
    prevent_destroy = true
  }
}

output "vault_ids" {
  description = "Vault IDs indexed by stable scope key."
  value = {
    for key, vault in opadmin_vault.service : key => vault.id
  }
}
