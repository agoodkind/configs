# Connect Tack's OpenTofu workspace to Proxmox and its guests.

provider "proxmox" {
  endpoint  = local.service_mapping.vault_hypervisor.api_endpoint
  api_token = "${local.proxmox_token_principal}=${var.vault_proxmox_token_secret}"
  insecure  = true

  ssh {
    agent    = true
    username = "root"
    node {
      name    = "vault"
      address = local.service_mapping.vault_hypervisor.fqdn
    }
  }
}

provider "pveguest" {
  nodes           = local.nodes
  smtp2go_api_key = var.vault_smtp2go_api_key
}

provider "proxmox" {
  alias     = "hosts"
  for_each  = yamldecode(file("${path.module}/../../modules/configuration/tack/prod/hosts.yaml"))
  endpoint  = module.configuration.k3s_hosts[each.key].endpoint
  api_token = "${module.configuration.k3s_hosts[each.key].token_principal}=${local.k3s_host_tokens[each.key]}"
  insecure  = module.configuration.k3s_hosts[each.key].insecure

  ssh {
    agent    = true
    username = module.configuration.k3s_hosts[each.key].lock_endpoint.user
    node {
      name    = module.configuration.k3s_hosts[each.key].node_name
      address = module.configuration.k3s_hosts[each.key].lock_endpoint.address
    }
  }
}

variable "k3s_host_tokens" {
  description = "Additional Proxmox API token secrets keyed by declared K3s host."
  type        = map(string)
  ephemeral   = true
  sensitive   = true
  default     = {}
}

locals {
  k3s_host_tokens = merge({ vault = var.vault_proxmox_token_secret }, var.k3s_host_tokens)
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    http     = { source = "hashicorp/http", version = ">= 3.0" }
    proxmox  = { source = "bpg/proxmox", version = "0.125.1" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    remote   = { source = "tenstad/remote", version = ">= 0.2.1" }
    linux    = { source = "labbs/linux", version = "1.3.0" }
  }
}
