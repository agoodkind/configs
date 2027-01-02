# This file declares OpenTofu provider constraints that proxmox/access module uses to manage Proxmox users, pools, tokens, and OpenBao KV secrets.

terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox = { source = "bpg/proxmox", version = "0.127.1" }
    vault   = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}
