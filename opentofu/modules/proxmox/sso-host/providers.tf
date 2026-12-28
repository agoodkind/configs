# This file declares OpenTofu provider requirements that proxmox/sso-host uses to manage Cloudflare Tunnel and SSH CA files on Proxmox hosts.

terraform {
  required_version = ">= 1.11"
  required_providers {
    goodkind-linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
  }
}
