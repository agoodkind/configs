# This file defines OpenTofu version requirements and provider configurations that seaweedfs/prod uses to authenticate with 1Password and Proxmox.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "onepassword" {}

# LAB-234 verifies this workspace after vp6670 removed broad deployment permissions.
provider "pveguest" {
  nodes = { (local.host.name) = {
    endpoint  = local.host.api_endpoint
    api_token = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"
    insecure  = true
  } }
}
