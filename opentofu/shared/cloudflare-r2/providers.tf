# This file configures OpenBao and Cloudflare providers that shared/cloudflare-r2 uses to manage Cloudflare R2 buckets and lifecycle rules.

locals {
  approle_login_path       = "auth/approle/login"
  cloudflare_r2_token_path = "cloudflare_shared/r2-api-token"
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

ephemeral "vault_kv_secret_v2" "cloudflare_r2_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_r2_token_path
}

provider "cloudflare" {
  api_token = local.cloudflare_r2_api_token
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    vault      = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}
