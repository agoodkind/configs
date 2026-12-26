# This file declares OpenTofu provider constraints that proxmox/access module uses to manage Proxmox users, pools, tokens, and 1Password items.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.127.0" }
  }
}
