# This file configures Proxmox and 1Password providers that proxmox/access/vp6670 uses to mint scoped opentofu@pve tokens.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.127.0" }
  }
}

provider "onepassword" {}

provider "proxmox" {
  endpoint  = module.host_inventory.api_endpoint
  api_token = local.access_api_token
  insecure  = true
}
