# This file configures 1Password and Proxmox guest providers that kubernetes/infra/collingwood uses to bootstrap Collingwood control-plane K3s nodes.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "onepassword" {}

provider "pveguest" {
  nodes = local.proxmox_nodes
}
