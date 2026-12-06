terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox  = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "proxmox" {
  endpoint  = "https://${local.management_fqdn}:8006"
  api_token = local.api_token
  insecure  = true

  ssh {
    agent    = true
    username = "root"
    node {
      name    = local.inventory.host.name
      address = local.management_fqdn
    }
  }
}

provider "pveguest" {
  nodes = { (local.inventory.host.name) = {
    endpoint  = "https://${local.management_fqdn}:8006"
    api_token = local.api_token
    insecure  = true
  } }
}

variable "vault_proxmox_token_secret" {
  description = "Secret of the Proxmox API token for the hypervisor"
  type        = string
  sensitive   = true
}

variable "vault_tofu_state_passphrase" {
  description = "Passphrase that encrypts the OpenTofu state and plan files"
  type        = string
  sensitive   = true
}

variable "vault_seaweedfs_s3_access_key" {
  description = "SeaweedFS S3 access key for k3s etcd snapshots"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_seaweedfs_s3_secret_key" {
  description = "SeaweedFS S3 secret key for k3s etcd snapshots"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_k3s_server_token" {
  description = "Production k3s server token"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_ghcr_pull_token" {
  description = "Production GHCR pull token"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_k3s_database_url" {
  description = "Production application database URL"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_k3s_audit_operator_dsn" {
  description = "Production application audit operator DSN"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_k3s_fdb_bootstrap" {
  description = "Initial production FoundationDB cluster descriptor"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_search_password" {
  description = "Production search runtime password"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_search_cursor_key" {
  description = "Production search cursor key"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_search_ca" {
  description = "Production search CA certificate"
  type        = string
  sensitive   = true
  ephemeral   = true
}
