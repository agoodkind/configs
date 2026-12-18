# This file supplies server credentials that Terrakube uses to start Connect independently of workspace tokens.

variable "connect_credentials_base64" {
  type        = string
  description = "Base64 encoding of 1password-credentials.json for Terrakube Connect."
  sensitive   = true
  ephemeral   = true
}

resource "terrakube_workspace_variable" "connect_credentials" {
  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = local.workspace_ids.terrakube-service
  key              = "TF_VAR_connect_credentials_base64"
  value_wo         = var.connect_credentials_base64
  value_wo_version = module.terrakube_contracts.connect_credentials_version
  description      = "1Password Connect server credentials for Kubernetes"
  category         = "ENV"
  sensitive        = true
  hcl              = false
}
