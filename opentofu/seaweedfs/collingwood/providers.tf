# This file defines OpenTofu version requirements and provider configurations that seaweedfs/collingwood uses to authenticate with OpenBao, Collingwood Proxmox hypervisors, and Collingwood storage K3s.

locals {
  approle_login_path   = "auth/approle/login"
  proxmox_tls_insecure = true
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    helm       = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    pveguest   = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
    vault      = { source = "hashicorp/vault", version = ">= 5.14.0" }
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
  nodes = local.pveguest_nodes
}

provider "kubernetes" {
  host                   = module.cluster_contract.api_endpoint
  cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
  token                  = local.k8s_deployer_token
}

provider "helm" {
  kubernetes = {
    host                   = module.cluster_contract.api_endpoint
    cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
    token                  = local.k8s_deployer_token
  }
}
