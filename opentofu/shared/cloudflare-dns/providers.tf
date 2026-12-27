# This file configures Cloudflare and Vault providers that shared/cloudflare-dns uses to manage DNS zones, certificates, and tunnel lookups.

locals {
  approle_login_path                 = "auth/approle/login"
  cloudflare_api_token_path          = "cloudflare_shared/api-token"
  cloudflare_certificates_token_path = "cloudflare_shared/goodkind-io-certificates-api-token"
  cloudflare_silver_dns_token_path   = "cloudflare_shared/silver-flare-dns-api-token"
  cloudflare_tack_dns_token_path     = "cloudflare_shared/tack-dns-api-token"
  cloudflare_tunnel_token_path       = "cloudflare_shared/tunnel-api-token"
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

ephemeral "vault_kv_secret_v2" "cloudflare_goodkind_io_certificates_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_certificates_token_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_silver_flare_dns_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_silver_dns_token_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_tack_dns_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_tack_dns_token_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_tunnel_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_tunnel_token_path
}

provider "cloudflare" {
  api_token = local.cloudflare_api_token
}

provider "cloudflare" {
  alias     = "certificates"
  api_token = local.cloudflare_certificates_api_token
}

provider "cloudflare" {
  alias     = "dns"
  api_token = local.cloudflare_api_token
}

provider "cloudflare" {
  alias     = "dns_silver"
  api_token = local.cloudflare_silver_dns_api_token
}

provider "cloudflare" {
  alias     = "dns_tack"
  api_token = local.cloudflare_tack_dns_api_token
}

provider "cloudflare" {
  alias     = "tunnels"
  api_token = local.cloudflare_tunnel_api_token
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    vault      = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}
