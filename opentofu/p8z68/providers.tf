# This file configures Proxmox, pveguest, and 1Password providers that p8z68 uses to manage Suburban hypervisor and QA guests.

provider "onepassword" {}

locals {
  proxmox_host_token_title     = "opentofu-host-token"
  proxmox_acme_token_title     = "opentofu-acme-token"
  proxmox_host_token_principal = "opentofu@pve!host"
  proxmox_acme_token_principal = "opentofu@pve!acme"
}

ephemeral "onepassword_item" "proxmox_p8z68_v_lx_api_token" {
  vault = module.vault_proxmox_p8z68_v_lx.id
  title = local.proxmox_host_token_title
}

ephemeral "onepassword_item" "proxmox_p8z68_v_lx_acme_api_token" {
  vault = module.vault_proxmox_p8z68_v_lx.id
  title = local.proxmox_acme_token_title
}

ephemeral "onepassword_item" "proxmox_p8z68_v_lx_access_api_token" {
  vault = module.vault_proxmox_p8z68_v_lx.id
  title = "access-api-token"
}

ephemeral "onepassword_item" "proxmox_p8z68_v_lx_acme_cloudflare_token" {
  vault = module.vault_proxmox_p8z68_v_lx.id
  title = "acme-cloudflare-token"
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.vault_proxmox_p8z68_v_lx.id
  title = "deployment-ssh-p384"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.vault_smtp2go_shared.id
  title = "api-key"
}

provider "proxmox" {
  alias     = "suburban"
  endpoint  = "${module.inventory.host.api_endpoint}/"
  api_token = "${local.proxmox_host_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
  insecure  = true

  ssh {
    agent       = false
    username    = "root"
    private_key = ephemeral.onepassword_item.deployment_ssh_key.password
    node {
      name    = module.inventory.host.proxmox_node
      address = module.inventory.host.management_ipv6
    }
  }
}

provider "proxmox" {
  alias     = "acme"
  endpoint  = "${module.inventory.host.api_endpoint}/"
  api_token = "${local.proxmox_acme_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_acme_api_token.password}"
  insecure  = true
}

provider "pveguest" {
  nodes = {
    (module.inventory.host.pveguest_node_key) = {
      endpoint  = module.inventory.host.api_endpoint
      api_token = "${local.proxmox_host_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
      insecure  = true
      node_name = module.inventory.host.proxmox_node
    }
  }

  smtp2go_api_key = data.onepassword_item.smtp2go_api_key.password
}

provider "proxmox" {
  alias     = "access"
  endpoint  = "${module.inventory.host.api_endpoint}/"
  api_token = "${local.proxmox_access_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_access_api_token.password}"
  insecure  = true
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.127.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.15" }
    linux       = { source = "labbs/linux", version = "1.3.0" }
  }
}
