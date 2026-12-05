module "vaults" {
  source = "../../modules/shared/onepassword-vaults"

  scopes = jsondecode(file("${path.module}/scopes.json"))
}

moved {
  from = module.vaults.opadmin_vault.service["tack/qa"]
  to   = module.vaults.opadmin_vault.service["suburban/qa/tack"]
}

moved {
  from = module.vaults.opadmin_vault.service["tack/prod"]
  to   = module.vaults.opadmin_vault.service["vault/prod/tack"]
}

moved {
  from = module.vaults.opadmin_vault.service["suburban/qa/tack"]
  to   = module.vaults.opadmin_vault.service["tack-qa"]
}

moved {
  from = module.vaults.opadmin_vault.service["vault/prod/tack"]
  to   = module.vaults.opadmin_vault.service["tack-prod"]
}

module "configuration" {
  source = "../../modules/shared/onepassword-vaults/configuration"
}

output "vault_ids" {
  value = module.vaults.vault_ids
}
