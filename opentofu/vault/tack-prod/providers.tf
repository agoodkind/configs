# Connect Tack's OpenTofu workspace to Proxmox and its guests.

locals {
  vault_api_host = module.configuration.k3s_hosts.vault
  connections = {
    vault = {
      endpoint  = local.vault_api_host.endpoint
      api_token = "${local.vault_api_host.token_principal}=${var.vault_proxmox_token_secret}"
      insecure  = local.vault_api_host.insecure
    }
  }
  vault_nodes = {
    for key, host in module.configuration.k3s_hosts : key => host
    if host.installation == "vault"
  }
}

provider "proxmox" {
  endpoint  = local.connections.vault.endpoint
  api_token = local.connections.vault.api_token
  insecure  = local.connections.vault.insecure

  ssh {
    agent    = true
    username = local.vault_api_host.lock_endpoint.user
    dynamic "node" {
      for_each = local.vault_nodes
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
