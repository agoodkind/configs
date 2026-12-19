# This file configures 1Password and pveguest providers that onepassword/connect uses to deploy K3s and Connect on VM 129.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "onepassword" {}

locals {
  proxmox_token_format = "%s=%s"
  proxmox_insecure     = true
}

provider "pveguest" {
  nodes = local.proxmox_nodes
}
