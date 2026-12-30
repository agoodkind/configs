# This file configures OpenBao, Proxmox guest, Kubernetes, Helm, and random providers that kubernetes/monitoring/collingwood uses to manage Collingwood monitoring K3s nodes and cluster resources.

locals {
  approle_login_path   = "auth/approle/login"
  proxmox_tls_insecure = true
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    helm       = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    pveguest   = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.21" }
    random     = { source = "hashicorp/random", version = ">= 3.8.1" }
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
  client_certificate     = local.cluster_admin_client_certificate
  client_key             = local.cluster_admin_client_key
}

provider "helm" {
  kubernetes = {
    host                   = module.cluster_contract.api_endpoint
    cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
    client_certificate     = local.cluster_admin_client_certificate
    client_key             = local.cluster_admin_client_key
  }
}
