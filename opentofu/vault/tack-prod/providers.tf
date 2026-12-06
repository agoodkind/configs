# This file configures Proxmox, pveguest, and 1Password providers that vault/tack-prod uses to deploy production Tack infrastructure.

provider "onepassword" {}

ephemeral "onepassword_item" "proxmox_vp6670_api_token" {
  vault = module.contracts.onepassword_vaults["proxmox-vp6670"]
  title = "api-token"
}

ephemeral "onepassword_item" "smtp2go_api_key" {
  vault = module.contracts.onepassword_vaults["smtp2go-shared"]
  title = "api-key"
}

ephemeral "onepassword_item" "seaweedfs_s3_access_key" {
  vault = module.contracts.onepassword_vaults["seaweedfs-prod"]
  title = "s3-access-key"
}

ephemeral "onepassword_item" "seaweedfs_s3_secret_key" {
  vault = module.contracts.onepassword_vaults["seaweedfs-prod"]
  title = "s3-secret-key"
}

ephemeral "onepassword_item" "tack_ghcr_pull_token" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "tack_k3s_database_url" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "k3s-database-url"
}

ephemeral "onepassword_item" "tack_k3s_audit_operator_dsn" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "k3s-audit-operator-dsn"
}

ephemeral "onepassword_item" "tack_search_password" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "search-password"
}

ephemeral "onepassword_item" "tack_search_cursor_key" {
  vault = module.contracts.onepassword_vaults["tack-prod"]
  title = "search-cursor-key"
}

provider "proxmox" {
  endpoint  = local.service_mapping.vault_hypervisor.api_endpoint
  api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_vp6670_api_token.password}"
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
  smtp2go_api_key = ephemeral.onepassword_item.smtp2go_api_key.password
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    http        = { source = "hashicorp/http", version = ">= 3.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest    = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    remote      = { source = "tenstad/remote", version = ">= 0.2.1" }
    linux       = { source = "labbs/linux", version = "1.3.0" }
  }
}
