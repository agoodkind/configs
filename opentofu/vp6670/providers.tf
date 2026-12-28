# This file configures OpenTofu providers that vp6670 uses to manage hypervisor hardware and guest instances.

locals {
  approle_login_path = "auth/approle/login"
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    goodkind_linux = { source = "registry.tf.infra.goodkind.io/goodkind/linux", version = ">= 1.3.5" }
    http           = { source = "hashicorp/http", version = ">= 3.0" }
    linux          = { source = "labbs/linux", version = "1.3.0" }
    proxmox        = { source = "bpg/proxmox", version = "0.127.0" }
    pveguest       = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.19" }
    random         = { source = "hashicorp/random", version = ">= 3.9.1" }
    smtp2go        = { source = "registry.tf.infra.goodkind.io/goodkind/smtp2go", version = ">= 0.1.0" }
    vault          = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}

provider "vault" {
  skip_child_token = true

  auth_login {
    path = local.approle_login_path

    parameters = {
      role_id   = local.vault_role_id
      secret_id = local.vault_secret_id
    }
  }
}

provider "proxmox" {
  endpoint  = local.host.api_endpoint
  api_token = local.api_token
  insecure  = true
  ssh {
    agent       = false
    username    = "root"
    private_key = local.deployment_ssh_key
  }
}

provider "proxmox" {
  alias     = "access"
  endpoint  = local.host.api_endpoint
  api_token = "${module.contracts.proxmox_access_token_principal}=${local.proxmox_access_api_token}"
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
  smtp2go_api_key = local.smtp2go_api_key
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
    private_key = local.deployment_ssh_key
  }
}

provider "goodkind_linux" {
  ssh = {
    host        = local.host.management_fqdn
    host_key    = local.host.ssh_host_key
    agent       = false
    private_key = local.deployment_ssh_key
  }
}

provider "smtp2go" {
  api_key = local.smtp2go_api_key
}
