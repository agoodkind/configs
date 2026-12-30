# This file configures Proxmox guest, Kubernetes, and Helm providers that kubernetes/infra/collingwood uses to manage Collingwood control-plane K3s nodes, tenant namespaces, and cluster agents.

terraform {
  required_version = ">= 1.11"
  required_providers {
    helm       = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    pveguest   = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "pveguest" {
  nodes = local.proxmox_nodes
}

provider "kubernetes" {
  host                   = local.k3s_api_endpoint
  cluster_ca_certificate = local.k3s_cluster_ca_certificate
  client_certificate     = local.k3s_admin_client_certificate
  client_key             = local.k3s_admin_client_key
}

provider "helm" {
  kubernetes = {
    host                   = local.k3s_api_endpoint
    cluster_ca_certificate = local.k3s_cluster_ca_certificate
    client_certificate     = local.k3s_admin_client_certificate
    client_key             = local.k3s_admin_client_key
  }
}
