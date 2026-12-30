# This file configures OpenBao and Tailscale providers that shared/tailscale uses to manage tailnet access policies and subnet route auto-approvals.

locals {
  approle_login_path          = "auth/approle/login"
  tailscale_oauth_secret_path = "tailscale/oauth-client"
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

ephemeral "vault_kv_secret_v2" "tailscale_oauth" {
  mount = local.secrets_kv_mount
  name  = local.tailscale_oauth_secret_path
}

provider "tailscale" {
  tailnet             = local.tailnet
  oauth_client_id     = local.tailscale_oauth_client_id
  oauth_client_secret = local.tailscale_oauth_client_secret
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    tailscale = { source = "tailscale/tailscale", version = "0.30.0" }
    vault     = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}
