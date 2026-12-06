# This file defines 1Password vault resources that shared/onepassword-vaults uses to provision and rename credential vaults without replacement.

terraform {
  required_version = ">= 1.11"
  required_providers {
    opadmin = {
      source  = "registry.opentofu.org/agoodkind/opadmin"
      version = ">= 0.1.0"
    }
  }
}

variable "vaults" {
  description = "Stable vault keys map to each 1Password vault title and description."
  type = map(object({
    title       = string
    description = string
  }))
  nullable = false

  validation {
    condition     = alltrue([for key in keys(var.vaults) : trimspace(key) != ""])
    error_message = "Each vault must have a nonempty stable key."
  }

  validation {
    condition = alltrue([
      for vault in values(var.vaults) : alltrue([
        can(regex("^[a-z][a-z0-9/-]*$", vault.title)),
        trimspace(vault.description) != "",
      ])
    ])
    error_message = "Each vault must declare a lowercase title and a nonempty description."
  }

  validation {
    condition     = length(distinct([for vault in values(var.vaults) : vault.title])) == length(var.vaults)
    error_message = "Each 1Password vault title must be unique."
  }
}

resource "opadmin_vault" "service" {
  for_each = var.vaults

  title               = each.value.title
  description         = each.value.description
  allow_admins_access = true
  force_destroy       = false

  lifecycle {
    prevent_destroy = true
  }
}

output "vault_ids" {
  description = "Vault IDs indexed by stable vault key."
  value = {
    for key, vault in opadmin_vault.service : key => vault.id
  }
}
