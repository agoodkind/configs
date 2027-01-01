# This file configures Terrakube and Vault providers that terrakube/workspaces uses to manage Terrakube workspaces and OpenBao AppRole variables.

terraform {
  required_version = ">= 1.11"
  required_providers {
    terrakube = { source = "azbuilder/terrakube", version = ">= 0.36.0" }
    vault     = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}

provider "terrakube" {
  endpoint = local.terrakube_api_endpoint
  token    = local.terrakube_api_token
}

provider "vault" {
  address          = local.secrets_internal_url
  skip_child_token = true

  auth_login {
    path = local.approle_login_path

    parameters = {
      role_id   = local.vault_role_id
      secret_id = local.vault_secret_id
    }
  }
}
