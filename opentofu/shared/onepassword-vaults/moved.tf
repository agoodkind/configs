# This file defines a one-time state move that shared/onepassword-vaults uses to rename kubernetes_collingwood to kubernetes_tack_prod_collingwood without replacing vault rdmfc5zw57pvasnp65gw4s3tbm.

moved {
  from = module.vaults.opadmin_vault.service["kubernetes_collingwood"]
  to   = module.vaults.opadmin_vault.service["kubernetes_tack_prod_collingwood"]
}
