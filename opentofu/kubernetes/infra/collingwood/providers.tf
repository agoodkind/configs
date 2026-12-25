# This file configures 1Password, Proxmox guest, and Kubernetes providers that kubernetes/infra/collingwood uses to manage Collingwood control-plane K3s nodes and tenant namespaces.

terraform {
  required_version = ">= 1.11"
  required_providers {
    kubernetes  = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "onepassword" {}

# LAB-234 verifies this workspace after vp6670 removed broad deployment permissions.
provider "pveguest" {
  nodes = local.proxmox_nodes
}

provider "kubernetes" {
  host                   = local.k3s_api_endpoint
  cluster_ca_certificate = local.k3s_cluster_ca_certificate
  client_certificate     = local.k3s_admin_client_certificate
  client_key             = local.k3s_admin_client_key
}
