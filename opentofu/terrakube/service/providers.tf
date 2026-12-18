# This file defines providers that terrakube/service uses to manage VM 126 and K3s.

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

locals {
  kubernetes_url_format = "https://[%s]:6443"
  proxmox_token_format  = "%s=%s"
  proxmox_insecure      = true
}

provider "pveguest" {
  nodes = local.proxmox_nodes
}

provider "kubernetes" {
  host                   = local.kubernetes_client.host
  cluster_ca_certificate = local.kubernetes_client.cluster_ca_certificate
  client_certificate     = local.kubernetes_client.client_certificate
  client_key             = local.kubernetes_client.client_key
}

provider "helm" {
  kubernetes = local.kubernetes_client
}
