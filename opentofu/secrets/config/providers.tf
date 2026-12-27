# This file configures Vault provider authentication that secrets/config uses to manage OpenBao mounts, auth backends, and workspace RBAC policies.

terraform {
  required_version = ">= 1.11"
  required_providers {
    vault = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}

provider "vault" {
  address = local.secrets_internal_url

  auth_login {
    path = local.approle_login_path

    parameters = {
      role_id   = local.vault_role_id
      secret_id = local.vault_secret_id
    }
  }
}
