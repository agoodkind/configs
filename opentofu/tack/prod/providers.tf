# Connect Tack's OpenTofu workspace to Proxmox and its guests.

locals {
  vp6670_api_host = module.configuration.k3s_hosts.vp6670
  connections = {
    vp6670 = {
      endpoint  = local.vp6670_api_host.endpoint
      api_token = "${local.vp6670_api_host.token_principal}=${var.vp6670_proxmox_token_secret}"
      insecure  = local.vp6670_api_host.insecure
    }
  }
  vp6670_nodes = {
    for key, host in module.configuration.k3s_hosts : key => host
    if host.installation == "vp6670"
  }
}

provider "proxmox" {
  endpoint  = local.connections.vp6670.endpoint
  api_token = local.connections.vp6670.api_token
  insecure  = local.connections.vp6670.insecure

  ssh {
    agent    = true
    username = local.vp6670_api_host.lock_endpoint.user
    dynamic "node" {
      for_each = local.vp6670_nodes
      content {
        name    = node.value.node_name
        address = node.value.lock_endpoint.address
      }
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
    docker   = { source = "kreuzwerker/docker", version = "4.7.0" }
    skopeo2  = { source = "bsquare-corp/skopeo2", version = "1.3.0" }
    http     = { source = "hashicorp/http", version = ">= 3.0" }
    proxmox  = { source = "bpg/proxmox", version = "0.125.1" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    remote   = { source = "tenstad/remote", version = ">= 0.2.1" }
    linux    = { source = "labbs/linux", version = "1.3.0" }
  }
}
