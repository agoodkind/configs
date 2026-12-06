# This file configures Proxmox, pveguest, and 1Password providers that vault/seaweedfs uses to manage SeaweedFS guests.

provider "onepassword" {}

ephemeral "onepassword_item" "proxmox_vp6670_api_token" {
  vault = module.contracts.onepassword_vaults["proxmox-vp6670"]
  title = "api-token"
}

provider "proxmox" {
  endpoint  = local.service_mapping.vault_hypervisor.api_endpoint
  api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_vp6670_api_token.password}"
  insecure  = true
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest    = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    http        = { source = "hashicorp/http", version = ">= 3.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
  }
}

provider "pveguest" {
  nodes = { vault = {
    endpoint  = local.service_mapping.vault_hypervisor.api_endpoint
    api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_vp6670_api_token.password}"
    insecure  = true
  } }
}
