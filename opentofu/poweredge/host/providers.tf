# This file configures Proxmox, pveguest, and 1Password providers that poweredge/host uses to manage PowerEdge hypervisor.

provider "onepassword" {}

ephemeral "onepassword_item" "proxmox_xr11_api_token" {
  vault = module.contracts.onepassword_vaults.proxmox_xr11
  title = "api-token"
}

ephemeral "onepassword_item" "proxmox_xr11_access_api_token" {
  vault = module.contracts.onepassword_vaults.proxmox_xr11
  title = "access-api-token"
}

ephemeral "onepassword_item" "proxmox_xr11_acme_cloudflare_token" {
  vault = module.contracts.onepassword_vaults.proxmox_xr11
  title = "acme-cloudflare-token"
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.contracts.onepassword_vaults.proxmox_xr11
  title = "deployment-ssh-key"
}

data "onepassword_item" "deployment_ssh_key" {
  vault = module.contracts.onepassword_vaults.proxmox_xr11
  title = "deployment-ssh-key"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.contracts.onepassword_vaults.smtp2go_shared
  title = "api-key"
}

data "onepassword_item" "cloudflared_tunnel_token" {
  vault = module.contracts.onepassword_vaults.proxmox_xr11
  title = "cloudflared-tunnel-token"
}

provider "proxmox" {
  alias     = "poweredge"
  endpoint  = "https://[${local.host.ipv6}]:8006/"
  api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_xr11_api_token.password}"
  insecure  = true
}

provider "proxmox" {
  alias     = "access"
  endpoint  = "https://[${local.host.ipv6}]:8006/"
  api_token = "${local.proxmox_access_token_principal}=${ephemeral.onepassword_item.proxmox_xr11_access_api_token.password}"
  insecure  = true
}

provider "pveguest" {
  nodes = {
    poweredge = {
      endpoint  = "https://${local.host.ipv4}:8006"
      api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_xr11_api_token.password}"
      insecure  = true
    }
  }
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    http        = { source = "hashicorp/http", version = ">= 3.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.4" }
    remote      = { source = "tenstad/remote", version = ">= 0.2.1" }
    linux       = { source = "labbs/linux", version = "1.3.0" }
  }
}
