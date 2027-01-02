# This workspace uses one Proxmox token for four workload VMs and their guest agents.
terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox  = { source = "bpg/proxmox", version = "0.127.1" }
    pveguest = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.19" }
    vault    = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}

provider "vault" {
  skip_child_token = true
  auth_login {
    path = "auth/approle/login"
    parameters = {
      role_id   = var.vault_role_id
      secret_id = var.vault_secret_id
    }
  }
}

provider "proxmox" {
  endpoint  = local.host.api_endpoint
  api_token = local.api_token
  insecure  = true
}

provider "pveguest" {
  nodes = { (local.host.name) = {
    endpoint  = local.host.api_endpoint
    api_token = local.api_token
    insecure  = true
  } }
}
