# This file configures OpenBao and Dell Redfish providers that idrac/collingwood uses to manage Collingwood Dell iDRAC9 settings.

locals {
  approle_login_path = "auth/approle/login"
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    redfish = { source = "dell/redfish", version = ">= 1.6.3" }
    vault   = { source = "hashicorp/vault", version = ">= 5.14.0" }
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

provider "redfish" {
  redfish_servers = local.redfish_servers
}
