# This file supplies separate SSH keys that Terrakube uses for Proxmox host deployments.

locals {
  deployment_key_title = "deployment-ssh-p384"
  deployment_key_env   = "DEPLOYMENT_SSH_PRIVATE_KEY"
}

ephemeral "onepassword_item" "p8z68_deployment_key" {
  provider = onepassword.p8z68
  vault    = module.vault_proxmox_p8z68_v_lx.id
  title    = local.deployment_key_title
}

resource "terrakube_workspace_variable" "p8z68_deployment_key" {
  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = local.workspace_ids.p8z68
  key              = local.deployment_key_env
  value_wo         = ephemeral.onepassword_item.p8z68_deployment_key.password
  value_wo_version = 1
  description      = "P-384 SSH key for p8z68 deployments"
  category         = local.env_variable_category
  sensitive        = true
  hcl              = false
}

ephemeral "onepassword_item" "vp6670_deployment_key" {
  provider = onepassword.vp6670
  vault    = module.vault_proxmox_vp6670.id
  title    = local.deployment_key_title
}

resource "terrakube_workspace_variable" "vp6670_deployment_key" {
  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = local.workspace_ids.vp6670
  key              = local.deployment_key_env
  value_wo         = ephemeral.onepassword_item.vp6670_deployment_key.password
  value_wo_version = 1
  description      = "P-384 SSH key for vp6670 deployments"
  category         = local.env_variable_category
  sensitive        = true
  hcl              = false
}

ephemeral "onepassword_item" "xr11_deployment_key" {
  provider = onepassword.xr11
  vault    = module.vault_proxmox_xr11.id
  title    = local.deployment_key_title
}

resource "terrakube_workspace_variable" "xr11_deployment_key" {
  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = local.workspace_ids.xr11
  key              = local.deployment_key_env
  value_wo         = ephemeral.onepassword_item.xr11_deployment_key.password
  value_wo_version = 1
  description      = "P-384 SSH key for xr11 deployments"
  category         = local.env_variable_category
  sensitive        = true
  hcl              = false
}
