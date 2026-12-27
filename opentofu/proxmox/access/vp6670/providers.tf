# This file configures Proxmox and OpenBao providers that proxmox/access/vp6670 uses to mint scoped opentofu@pve tokens.

locals {
  approle_login_path = "auth/approle/login"
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox = { source = "bpg/proxmox", version = "0.127.0" }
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

provider "proxmox" {
  endpoint  = module.host_inventory.api_endpoint
  api_token = local.access_api_token
  insecure  = true
}
