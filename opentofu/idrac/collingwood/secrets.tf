# This file reads ephemeral OpenBao credentials that idrac/collingwood passes to Dell Redfish endpoints without storing passwords in OpenTofu state.

locals {
  r640_idrac_cred_path = "idrac_proxy/r640-idrac-password"
  xr11_idrac_cred_path = "idrac_proxy/xr11-idrac-password"
}

ephemeral "vault_kv_secret_v2" "r640_idrac_password" {
  mount = local.secrets_kv_mount
  name  = local.r640_idrac_cred_path
}

ephemeral "vault_kv_secret_v2" "xr11_idrac_password" {
  mount = local.secrets_kv_mount
  name  = local.xr11_idrac_cred_path
}
