# This file declares 1Password vaults that OpenTofu manages through opadmin for all Configs workspaces.

module "vaults" {
  source = "../../modules/shared/onepassword-vaults"

  vaults = jsondecode(file("${path.module}/vaults.json"))
}

output "vault_ids" {
  value = module.vaults.vault_ids
}
