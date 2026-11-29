module "vaults" {
  source = "../../modules/shared/onepassword-vaults"

  scopes = {
    "suburban/qa/tack" = {
      host        = "suburban"
      environment = "qa"
      concern     = "tack"
    }
    "vault/prod/tack" = {
      host        = "vault"
      environment = "prod"
      concern     = "tack"
    }
  }
}

moved {
  from = module.vaults.opadmin_vault.service["tack/qa"]
  to   = module.vaults.opadmin_vault.service["suburban/qa/tack"]
}

moved {
  from = module.vaults.opadmin_vault.service["tack/prod"]
  to   = module.vaults.opadmin_vault.service["vault/prod/tack"]
}

module "configuration" {
  source = "../../modules/shared/onepassword-vaults/configuration"
}

output "vault_ids" {
  value = module.vaults.vault_ids
}
