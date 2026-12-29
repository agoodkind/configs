# This file configures OpenBao, Proxmox guest, Kubernetes, and Helm providers that kubernetes/tack-prod/collingwood uses to manage Collingwood production Tack K3s nodes, namespaces, and operators.

locals {
  approle_login_path = "auth/approle/login"
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    helm       = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    pveguest   = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
    random     = { source = "hashicorp/random", version = ">= 3.9.1" }
    smtp2go    = { source = "registry.tf.infra.goodkind.io/goodkind/smtp2go", version = ">= 0.1.0" }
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
  nodes = {
    (local.host.name) = {
      endpoint  = local.host.api_endpoint
      api_token = local.proxmox_api_token
      insecure  = true
    }
    (local.r640_host.name) = {
      endpoint  = local.r640_host.api_endpoint
      api_token = local.proxmox_r640_api_token
      insecure  = true
    }
  }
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
  registries = [{
    url      = local.ghcr_registry_url
    username = local.k3s_registry_username
    password = local.ghcr_pull_token
  }]
}

provider "smtp2go" {
  api_key = local.smtp2go_api_key
}
