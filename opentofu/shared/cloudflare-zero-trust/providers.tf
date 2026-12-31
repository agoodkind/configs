# This file configures Cloudflare, pveguest, and Vault providers that shared/cloudflare-zero-trust uses to manage tunnels and Zero Trust access.

locals {
  approle_login_path             = "auth/approle/login"
  cloudflare_tunnel_routes_path  = "cloudflare_shared/tunnel-routes-api-token"
  cloudflare_tunnel_path         = "cloudflare_shared/tunnel-api-token"
  cloudflare_zero_trust_path     = "cloudflare_shared/zero-trust-api-token"
  cloudflare_account_minter_path = "cloudflare_shared/account-token-minter"
  proxmox_vp6670_pool_token_path = "proxmox_collingwood_vp6670_1/opentofu-pool-kubernetes-token"
  proxmox_tls_insecure           = true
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

ephemeral "vault_kv_secret_v2" "cloudflare_tunnel_routes_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_tunnel_routes_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_tunnel_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_tunnel_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_zero_trust_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_zero_trust_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_account_token_minter" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_account_minter_path
}

ephemeral "vault_kv_secret_v2" "proxmox_vp6670_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_vp6670_pool_token_path
}

provider "cloudflare" {
  alias     = "tunnel_routes"
  api_token = local.cloudflare_tunnel_routes_api_token
}

provider "cloudflare" {
  alias     = "tunnels"
  api_token = local.cloudflare_tunnel_api_token
}

provider "cloudflare" {
  alias     = "zero_trust"
  api_token = local.cloudflare_zero_trust_api_token
}

provider "cloudflare" {
  alias     = "token_minter"
  api_token = local.cloudflare_account_token_minter
}

provider "cloudflare" {
  alias     = "warp_connector"
  api_token = cloudflare_account_token.warp_connector.value
}

provider "pveguest" {
  nodes = local.pveguest_nodes
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    pveguest   = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.3" }
    vault      = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}
