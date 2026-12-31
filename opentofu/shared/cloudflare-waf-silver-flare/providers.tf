# Terrakube uses OpenBao credentials to manage broker firewall rules in Cloudflare.

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare = { source = "cloudflare/cloudflare", version = ">= 5.30.0" }
    github     = { source = "integrations/github", version = ">= 6.13.0" }
    vault      = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}

provider "vault" {
  skip_child_token = true

  auth_login {
    path = "auth/approle/login"

    parameters = {
      role_id   = local.vault_role_id
      secret_id = local.vault_secret_id
    }
  }
}

ephemeral "vault_kv_secret_v2" "waf" {
  mount = local.secrets_kv_mount
  name  = "silver_flare_waf/api-token"
}

provider "cloudflare" {
  api_token = local.waf_token
}
