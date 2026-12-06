terraform {
  required_version = ">= 1.11"
  required_providers {
    http     = { source = "hashicorp/http", version = ">= 3.0" }
    linux    = { source = "labbs/linux", version = "1.3.0" }
    proxmox  = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    remote   = { source = "tenstad/remote", version = ">= 0.2.1" }
  }
}

provider "proxmox" {
  endpoint  = "https://${local.management_fqdn}:8006"
  api_token = local.api_token
  insecure  = true
}

provider "pveguest" {
  nodes = { (local.inventory.host.name) = {
    endpoint  = "https://${local.management_fqdn}:8006"
    api_token = local.api_token
    insecure  = true
  } }
}

provider "linux" {
  ssh = {
    host     = local.management_fqdn
    host_key = local.inventory.host.ssh_host_key
  }
}

variable "vault_proxmox_token_secret" {
  description = "Secret of the Proxmox API token for the hypervisor"
  type        = string
  sensitive   = true
}

variable "vault_proxmox_acme_cloudflare_token" {
  description = "Cloudflare DNS token that the hypervisor uses for ACME DNS challenges"
  type        = string
  sensitive   = true
}

variable "vault_smtp2go_api_key" {
  description = "SMTP2GO API key that the hypervisor uses to send mail"
  type        = string
  sensitive   = true
}

variable "vault_tofu_state_passphrase" {
  description = "Passphrase that encrypts the OpenTofu state and plan files"
  type        = string
  sensitive   = true
}
