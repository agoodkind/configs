# This file moves Terrakube vault state to its renamed map key so shared/onepassword-vaults renames that vault in place.

moved {
  from = module.vaults.opadmin_vault.service["terrakube-prod"]
  to   = module.vaults.opadmin_vault.service["terrakube"]
}
