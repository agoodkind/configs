provider "proxmox" {
  endpoint  = module.configuration.host.identity.api_endpoint
  api_token = "${local.proxmox_token_principal}=${var.vp6670_proxmox_token_secret}"
  insecure  = true
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    http     = { source = "hashicorp/http", version = ">= 3.0" }
    proxmox  = { source = "bpg/proxmox", version = "0.116.0" }
  }
}

provider "pveguest" {
  nodes = { (module.configuration.host.node.key) = {
    node_name = module.configuration.host.node.name
    endpoint  = module.configuration.host.identity.api_endpoint
    api_token = "${local.proxmox_token_principal}=${var.vp6670_proxmox_token_secret}"
    insecure  = true
  } }
}
