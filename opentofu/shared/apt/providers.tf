# This file configures Cloudflare and Vault providers that shared/apt uses to manage Pages and DNS resources for apt.goodkind.io.

locals {
  approle_login_path          = "auth/approle/login"
  cloudflare_api_token_path   = "cloudflare_shared/api-token"
  cloudflare_pages_token_path = "cloudflare_shared/pages-api-token"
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

ephemeral "vault_kv_secret_v2" "cloudflare_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_api_token_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_pages_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_pages_token_path
}

provider "cloudflare" {
  alias     = "dns"
  api_token = local.cloudflare_api_token
}

provider "cloudflare" {
  alias     = "pages"
  api_token = local.cloudflare_pages_api_token
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    vault      = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}
