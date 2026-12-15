# This file configures Proxmox, pveguest, and 1Password providers that suburban/host uses to manage Suburban hypervisor and QA guests.

provider "onepassword" {}

ephemeral "onepassword_item" "proxmox_p8z68_v_lx_api_token" {
  vault = module.contracts.onepassword_vaults.proxmox_p8z68_v_lx
  title = "api-token"
}

ephemeral "onepassword_item" "proxmox_p8z68_v_lx_access_api_token" {
  vault = module.contracts.onepassword_vaults.proxmox_p8z68_v_lx
  title = "access-api-token"
}

ephemeral "onepassword_item" "proxmox_p8z68_v_lx_acme_cloudflare_token" {
  vault = module.contracts.onepassword_vaults.proxmox_p8z68_v_lx
  title = "acme-cloudflare-token"
}

ephemeral "onepassword_item" "deployment_ssh_key" {
  vault = module.contracts.onepassword_vaults.proxmox_p8z68_v_lx
  title = "deployment-ssh-key"
}

data "onepassword_item" "deployment_ssh_key" {
  vault = module.contracts.onepassword_vaults.proxmox_p8z68_v_lx
  title = "deployment-ssh-key"
}

data "onepassword_item" "smtp2go_api_key" {
  vault = module.contracts.onepassword_vaults.smtp2go_shared
  title = "api-key"
}

provider "proxmox" {
  alias     = "suburban"
  endpoint  = "https://[${local.suburban_hypervisor.ipv6}]:8006/"
  api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
  insecure  = true

  ssh {
    agent       = false
    username    = "root"
    private_key = ephemeral.onepassword_item.deployment_ssh_key.private_key_openssh
    node {
      name    = module.inventory.host.proxmox_node
      address = module.inventory.host.management_ipv6
    }
  }
}

provider "pveguest" {
  nodes = {
    (module.inventory.host.proxmox_node) = {
      endpoint  = module.inventory.host.api_endpoint
      api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
      insecure  = true
      node_name = module.inventory.host.proxmox_node
    }
  }

  smtp2go_api_key = data.onepassword_item.smtp2go_api_key.password
}

provider "proxmox" {
  alias     = "access"
  endpoint  = "https://[${local.suburban_hypervisor.ipv6}]:8006/"
  api_token = "${local.proxmox_access_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_access_api_token.password}"
  insecure  = true
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    http        = { source = "hashicorp/http", version = ">= 3.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
    remote      = { source = "tenstad/remote", version = ">= 0.2.1" }
    linux       = { source = "labbs/linux", version = "1.3.0" }
  }
}
