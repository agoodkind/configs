# This file wires trimmed AppRole credential locals that secrets/sso passes to its Vault provider block.

locals {
  vault_role_id   = trimspace(var.vault_role_id)
  vault_secret_id = trimspace(var.vault_secret_id)
}
