# This file configures 1Password and Proxmox guest providers that kubernetes/tack-qa/suburban uses to bootstrap the initial Suburban QA K3s server.

terraform {
  required_version = ">= 1.11"
  required_providers {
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
