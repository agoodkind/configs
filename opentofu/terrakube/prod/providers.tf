# Connect OpenTofu to Proxmox and guest resources for Terrakube.

terraform {
  required_version = ">= 1.11"
  required_providers {
    http     = { source = "hashicorp/http", version = ">= 3.0" }
    proxmox  = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "proxmox" {
  endpoint  = module.configuration.hypervisor.api_endpoint
  api_token = local.api_token
  insecure  = true

  ssh {
    agent    = true
    username = "root"
    node {
      name    = local.guest.node_name
      address = module.configuration.hypervisor.fqdn
    }
  }
}

provider "pveguest" {
  nodes = {
    (local.guest.node) = {
      endpoint  = module.configuration.hypervisor.api_endpoint
      api_token = local.api_token
      insecure  = true
      node_name = local.guest.node_name
    }
  }
}
