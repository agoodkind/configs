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
