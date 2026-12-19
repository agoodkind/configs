# This file configures 1Password, Kubernetes, Helm, Cloudflare, and temporary migration Proxmox guest providers for terrakube/service.

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare  = { source = "cloudflare/cloudflare", version = ">= 5.21.0" }
    helm        = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes  = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "onepassword" {}

provider "pveguest" {
  nodes = local.proxmox_nodes
}

provider "kubernetes" {
  host                   = local.k8s_api_endpoint
  cluster_ca_certificate = local.k8s_cluster_ca_certificate
  token                  = local.k8s_deployer_token
}

provider "helm" {
  kubernetes = {
    host                   = local.k8s_api_endpoint
    cluster_ca_certificate = local.k8s_cluster_ca_certificate
    token                  = local.k8s_deployer_token
  }
}

provider "cloudflare" {
  api_token = local.cloudflare_service_api_token
}
