# This file configures Vault provider authentication that secrets/workspaces uses to manage ordinary workspace OpenBao RBAC policies and AppRoles.

locals {
  approle_login_path = "auth/approle/login"
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    vault = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}

provider "vault" {
  skip_child_token = true

  auth_login {
    path = local.approle_login_path

    parameters = {
      role_id   = local.vault_role_id
      secret_id = local.vault_secret_id
    }
  }
}
