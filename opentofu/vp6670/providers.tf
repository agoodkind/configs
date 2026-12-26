# This file configures OpenTofu providers that vp6670 uses to manage hypervisor hardware and guest instances.

terraform {
  required_version = ">= 1.11"
  required_providers {
    http        = { source = "hashicorp/http", version = ">= 3.0" }
    linux       = { source = "labbs/linux", version = "1.3.0" }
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
  alias     = "access"
  endpoint  = local.host.api_endpoint
  api_token = "${module.contracts.proxmox_access_token_principal}=${ephemeral.onepassword_item.proxmox_access_api_token.password}"
  insecure  = true
}

provider "proxmox" {
  alias     = "acme"
  endpoint  = local.host.api_endpoint
  api_token = local.acme_api_token
  insecure  = true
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

provider "linux" {
  ssh = {
    host        = local.host.management_fqdn
    host_key    = local.host.ssh_host_key
    agent       = false
    private_key = ephemeral.onepassword_item.deployment_ssh_key.password
  }
}
