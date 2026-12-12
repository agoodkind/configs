# This file configures Proxmox, pveguest, and 1Password providers that suburban/clyde uses to manage Clyde guests.

provider "onepassword" {}

ephemeral "onepassword_item" "proxmox_p8z68_v_lx_api_token" {
  vault = module.contracts.onepassword_vaults.proxmox_p8z68_v_lx
  title = "api-token"
}

ephemeral "onepassword_item" "smtp2go_api_key" {
  vault = module.contracts.onepassword_vaults.smtp2go_shared
  title = "api-key"
}

provider "proxmox" {
  alias     = "suburban"
  endpoint  = "https://[${local.suburban_hypervisor.ipv6}]:8006/"
  api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
  insecure  = true
}

provider "pveguest" {
  nodes = {
    (module.suburban_config.node.key) = {
      endpoint  = "https://[${local.suburban_hypervisor.ipv6}]:8006"
      api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
      insecure  = true
      node_name = module.suburban_config.node.name
    }
  }

  smtp2go_api_key = ephemeral.onepassword_item.smtp2go_api_key.password
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    http        = { source = "hashicorp/http", version = ">= 3.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.1" }
  }
}
