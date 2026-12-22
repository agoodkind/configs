# This file configures 1Password, Proxmox guest, Kubernetes, and Helm providers that kubernetes/tack-qa/suburban uses to manage Suburban QA Tack K3s nodes, namespaces, and operators.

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
    (local.host.pveguest_node_key) = {
      endpoint  = local.host.api_endpoint
      api_token = local.api_token
      insecure  = true
      node_name = local.host.proxmox_node
    }
  }
}

provider "kubernetes" {
  host                   = module.cluster_contract.api_endpoint
  cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
  client_certificate     = one(ephemeral.onepassword_item.cluster_admin_client_certificate.file).content
  client_key             = one(ephemeral.onepassword_item.cluster_admin_client_key.file).content
}

provider "helm" {
  kubernetes = {
    host                   = module.cluster_contract.api_endpoint
    cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
    client_certificate     = one(ephemeral.onepassword_item.cluster_admin_client_certificate.file).content
    client_key             = one(ephemeral.onepassword_item.cluster_admin_client_key.file).content
  }
  registries = [{
    url      = local.ghcr_registry_url
    username = local.k3s_registry_username
    password = ephemeral.onepassword_item.ghcr_pull_token.password
  }]
}
