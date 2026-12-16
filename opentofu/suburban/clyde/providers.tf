# This file configures Proxmox, pveguest, and 1Password providers that suburban/clyde uses while detaching Clyde resources from state.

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
  endpoint  = module.inventory.host.api_endpoint
  api_token = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
  insecure  = true
}

provider "pveguest" {
  nodes = {
    (module.inventory.host.name) = {
      endpoint  = module.inventory.host.api_endpoint
      api_token = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
      insecure  = true
      node_name = module.inventory.host.proxmox_node
    }
  }

  smtp2go_api_key = ephemeral.onepassword_item.smtp2go_api_key.password
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.1" }
  }
}
