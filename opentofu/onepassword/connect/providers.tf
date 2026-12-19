# This file configures 1Password, Kubernetes, Helm, and Cloudflare providers that onepassword/connect uses to deploy 1Password Connect and publish its Cloudflare Tunnel.

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare  = { source = "cloudflare/cloudflare", version = ">= 5.21.0" }
    helm        = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes  = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
  }
}

provider "onepassword" {}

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
