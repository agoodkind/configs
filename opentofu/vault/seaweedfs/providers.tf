provider "proxmox" {
  endpoint  = local.service_mapping.vault_hypervisor.api_endpoint
  api_token = "${local.proxmox_token_principal}=${var.vault_proxmox_token_secret}"
  insecure  = true
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    http     = { source = "hashicorp/http", version = ">= 3.0" }
    proxmox  = { source = "tofu.home.arpa/agoodkind/proxmox", version = ">= 0.125.1" }
  }
}

provider "pveguest" {
  nodes = { vault = {
    endpoint  = local.service_mapping.vault_hypervisor.api_endpoint
    api_token = "${local.proxmox_token_principal}=${var.vault_proxmox_token_secret}"
    insecure  = true
  } }
}
