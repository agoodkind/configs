# This file configures Terrakube, 1Password, and Vault providers that terrakube/workspaces uses to manage Terrakube workspaces during dual-run cutover.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    terrakube   = { source = "azbuilder/terrakube", version = ">= 0.35.1" }
    vault       = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}

provider "onepassword" {}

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
