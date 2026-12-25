# This file supplies a private SSH key that Terrakube uses for vp6670 deployments.

ephemeral "onepassword_item" "vp6670_deployment_key" {
  provider = onepassword.vp6670
  vault    = module.vault_proxmox_vp6670.id
  title    = "deployment-ssh-p384"
}

resource "terrakube_workspace_variable" "vp6670_deployment_key" {
  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = local.workspace_ids.vp6670
  key              = "DEPLOYMENT_SSH_PRIVATE_KEY"
  value_wo         = ephemeral.onepassword_item.vp6670_deployment_key.password
  value_wo_version = 1
  description      = "P-384 SSH key for vp6670 deployments"
  category         = local.env_variable_category
  sensitive        = true
  hcl              = false
}
