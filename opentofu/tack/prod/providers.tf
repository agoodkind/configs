# This file configures Vault, Kubernetes, and Helm providers that tack/prod uses to manage production Tack workloads.

locals {
  approle_login_path = "auth/approle/login"
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    helm       = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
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
  registries = [{
    url      = local.ghcr_registry_url
    username = local.ghcr_username
    password = local.ghcr_pull_token
  }]
}
