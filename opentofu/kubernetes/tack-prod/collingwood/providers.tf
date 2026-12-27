# This file configures 1Password, Proxmox guest, Kubernetes, and Helm providers that kubernetes/tack-prod/collingwood uses to manage Collingwood production Tack K3s nodes, namespaces, and operators.

terraform {
  required_version = ">= 1.11"
  required_providers {
    helm        = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes  = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "onepassword" {}

provider "pveguest" {
  nodes = {
    (local.host.name) = {
      endpoint  = local.host.api_endpoint
      api_token = ephemeral.onepassword_item.proxmox_api_token.password
      insecure  = true
    }
    (local.r640_host.name) = {
      endpoint  = local.r640_host.api_endpoint
      api_token = ephemeral.onepassword_item.proxmox_r640_api_token.password
      insecure  = true
    }
  }
}

provider "pveguest" {
  alias = "storage"
  nodes = { (local.host.name) = {
    endpoint  = local.host.api_endpoint
    api_token = ephemeral.onepassword_item.proxmox_storage_api_token.password
    insecure  = true
  } }
}

provider "kubernetes" {
  host                   = module.cluster_contract.api_endpoint
  cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
  client_certificate     = ephemeral.onepassword_item.cluster_admin_client_certificate.file[0].content
  client_key             = ephemeral.onepassword_item.cluster_admin_client_key.file[0].content
}

provider "helm" {
  kubernetes = {
    host                   = module.cluster_contract.api_endpoint
    cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
    client_certificate     = ephemeral.onepassword_item.cluster_admin_client_certificate.file[0].content
    client_key             = ephemeral.onepassword_item.cluster_admin_client_key.file[0].content
  }
  registries = [{
    url      = local.ghcr_registry_url
    username = local.k3s_registry_username
    password = ephemeral.onepassword_item.ghcr_pull_token.password
  }]
}
