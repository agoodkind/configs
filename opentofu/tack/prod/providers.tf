# This file configures 1Password, Proxmox guest, Kubernetes, and Helm providers that tack/prod uses to manage production Tack workloads.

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
  nodes = { (local.host.name) = {
    endpoint  = local.host.api_endpoint
    api_token = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"
    insecure  = true
  } }
}

provider "kubernetes" {
  host                   = module.cluster_contract.api_endpoint
  cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
  token                  = ephemeral.onepassword_item.k8s_deployer_token.password
}

provider "helm" {
  kubernetes = {
    host                   = module.cluster_contract.api_endpoint
    cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
    token                  = ephemeral.onepassword_item.k8s_deployer_token.password
  }
  registries = [{
    url      = local.ghcr_registry_url
    username = local.ghcr_username
    password = ephemeral.onepassword_item.ghcr_pull_token.password
  }]
}
