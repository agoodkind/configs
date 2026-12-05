# OpenTofu uses Proxmox to create Terrakube's VM and pveguest to configure services
# inside it.

terraform {
  required_version = ">= 1.11"
  required_providers {
    postgresql = { source = "cyrilgdn/postgresql", version = "1.27.0" }
    tunnel     = { source = "dfns/tunnel", version = "1.10.3" }
    http       = { source = "hashicorp/http", version = ">= 3.0" }
    proxmox    = { source = "bpg/proxmox", version = "0.125.1" }
    pveguest   = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.9" }
  }
}

provider "proxmox" {
  endpoint  = module.configuration.service_mapping.vp6670_hypervisor.api_endpoint
  api_token = local.api_token
  insecure  = true

  ssh {
    agent    = true
    username = "root"
    node {
      name    = local.guest.node_name
      address = module.configuration.service_mapping.vp6670_hypervisor.fqdn
    }
  }
}

provider "pveguest" {
  nodes = {
    (local.guest.node) = {
      endpoint  = module.configuration.service_mapping.vp6670_hypervisor.api_endpoint
      api_token = local.api_token
      insecure  = true
      node_name = local.guest.node_name
    }
  }
}
