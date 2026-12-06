# This file configures Proxmox, pveguest, and 1Password providers that vault/host uses to manage Vault hypervisor.

provider "onepassword" {}

ephemeral "onepassword_item" "proxmox_vp6670_api_token" {
  vault = module.contracts.onepassword_vaults["proxmox-vp6670"]
  title = "api-token"
}

ephemeral "onepassword_item" "proxmox_vp6670_acme_cloudflare_token" {
  vault = module.contracts.onepassword_vaults["proxmox-vp6670"]
  title = "acme-cloudflare-token"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.contracts.onepassword_vaults["smtp2go-shared"]
  title = "api-key"
}

provider "proxmox" {
  endpoint  = local.vault_host.api_endpoint
  api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_vp6670_api_token.password}"
  insecure  = true
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest    = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
    http        = { source = "hashicorp/http", version = ">= 3.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
    remote      = { source = "tenstad/remote", version = ">= 0.2.1" }
    linux       = { source = "labbs/linux", version = "1.3.0" }
  }
}

provider "pveguest" {
  nodes = { vault = {
    endpoint  = local.vault_host.api_endpoint
    api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_vp6670_api_token.password}"
    insecure  = true
  } }
}
