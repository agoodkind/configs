# This file defines OpenTofu version requirements and provider configurations that seaweedfs/qa uses to authenticate with OpenBao and Proxmox.

locals {
  approle_login_path = "auth/approle/login"
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
    vault    = { source = "hashicorp/vault", version = ">= 5.14.0" }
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

provider "pveguest" {
  nodes = {
    (local.host.pveguest_node_key) = {
      endpoint  = local.host.api_endpoint
      api_token = local.proxmox_api_token
      insecure  = true
      node_name = local.host.proxmox_node
    }
  }
}
