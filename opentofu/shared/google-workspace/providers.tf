# This file configures Google and Vault providers that shared/google-workspace uses to manage Cloud Identity groups.

locals {
  approle_login_path          = "auth/approle/login"
  google_service_account_path = "google_workspace/service-account-json"
  google_project_id           = "goodkind-io"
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

ephemeral "vault_kv_secret_v2" "google_service_account" {
  mount = local.secrets_kv_mount
  name  = local.google_service_account_path
}

provider "google" {
  project     = local.google_project_id
  credentials = local.google_service_account_json
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    google = { source = "hashicorp/google", version = ">= 8.12.0" }
    vault  = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}
