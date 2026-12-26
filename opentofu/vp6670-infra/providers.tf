# This file configures OpenTofu providers that vp6670-infra uses to manage infrastructure virtual machines on vp6670.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.127.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.19" }
  }
}

provider "onepassword" {}

provider "proxmox" {
  endpoint  = local.host.api_endpoint
  api_token = local.api_token
  insecure  = true
  ssh {
    agent       = false
    username    = "root"
    private_key = ephemeral.onepassword_item.deployment_ssh_key.password
  }
}

provider "proxmox" {
  alias     = "sriov"
  endpoint  = local.host.api_endpoint
  api_token = local.sriov_api_token
  insecure  = true
}

provider "pveguest" {
  nodes = { (local.host.name) = {
    endpoint     = local.host.api_endpoint
    api_token    = local.api_token
    insecure     = true
    ethernet_api = "scoped"
  } }
  smtp2go_api_key = data.onepassword_item.smtp2go_api_key.password
}

provider "pveguest" {
  alias = "sriov"
  nodes = { (local.host.name) = {
    endpoint     = local.host.api_endpoint
    api_token    = local.sriov_api_token
    insecure     = true
    ethernet_api = "scoped"
  } }
}
