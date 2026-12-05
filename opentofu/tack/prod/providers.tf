provider "proxmox" {
  endpoint  = module.configuration.placement.identity.api_endpoint
  api_token = "${local.proxmox_token_principal}=${var.vp6670_proxmox_token_secret}"
  insecure  = true

  ssh {
    agent    = true
    username = "root"
    node {
      name    = module.configuration.placement.node.name
      address = module.configuration.placement.lock_endpoint.address
    }
  }
}

provider "pveguest" {
  nodes           = local.nodes
  smtp2go_api_key = var.vault_smtp2go_api_key
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    http     = { source = "hashicorp/http", version = ">= 3.0" }
    proxmox  = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    remote   = { source = "tenstad/remote", version = ">= 0.2.1" }
    linux    = { source = "labbs/linux", version = "1.3.0" }
  }
}
