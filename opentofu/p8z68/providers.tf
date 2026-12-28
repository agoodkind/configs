# This file configures Proxmox, pveguest, and Vault providers that p8z68 uses to manage Suburban hypervisor and QA guests.

locals {
  approle_login_path                 = "auth/approle/login"
  proxmox_host_token_path            = "proxmox_p8z68_v_lx/opentofu-host-token"
  proxmox_acme_token_path            = "proxmox_p8z68_v_lx/opentofu-acme-token"
  proxmox_access_token_path          = "proxmox_p8z68_v_lx/access-api-token"
  proxmox_acme_cloudflare_token_path = "proxmox_p8z68_v_lx/acme-cloudflare-token"
  deployment_ssh_key_path            = "proxmox_p8z68_v_lx/deployment-ssh-p384"
  cloudflared_token_path             = "proxmox_p8z68_v_lx/cloudflared-tunnel-token"
  smtp2go_api_key_path               = "smtp2go_shared/api-key"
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

ephemeral "vault_kv_secret_v2" "proxmox_p8z68_v_lx_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_host_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_p8z68_v_lx_acme_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_acme_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_p8z68_v_lx_access_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_access_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_p8z68_v_lx_acme_cloudflare_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_acme_cloudflare_token_path
}

ephemeral "vault_kv_secret_v2" "deployment_ssh_key" {
  mount = local.secrets_kv_mount
  name  = local.deployment_ssh_key_path
}

ephemeral "vault_kv_secret_v2" "smtp2go_api_key" {
  mount = local.secrets_kv_mount
  name  = local.smtp2go_api_key_path
}

ephemeral "vault_kv_secret_v2" "cloudflared_tunnel_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflared_token_path
}

provider "proxmox" {
  alias     = "suburban"
  endpoint  = "${module.inventory.host.api_endpoint}/"
  api_token = local.proxmox_api_token
  insecure  = true

  ssh {
    agent       = false
    username    = "root"
    private_key = local.deployment_ssh_key
    node {
      name    = module.inventory.host.proxmox_node
      address = module.inventory.host.management_ipv6
      port    = local.automation_ssh_port
    }
  }
}

provider "proxmox" {
  alias     = "acme"
  endpoint  = "${module.inventory.host.api_endpoint}/"
  api_token = local.proxmox_acme_api_token
  insecure  = true
}

provider "pveguest" {
  nodes = {
    (module.inventory.host.pveguest_node_key) = {
      endpoint  = module.inventory.host.api_endpoint
      api_token = local.proxmox_api_token
      insecure  = true
      node_name = module.inventory.host.proxmox_node
    }
  }
}

provider "proxmox" {
  alias     = "access"
  endpoint  = "${module.inventory.host.api_endpoint}/"
  api_token = "${local.proxmox_access_token_principal}=${local.proxmox_access_api_token}"
  insecure  = true
}

provider "smtp2go" {
  api_key = local.smtp2go_api_key
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    goodkind-linux = { source = "registry.tf.infra.goodkind.io/goodkind/linux", version = ">= 1.3.5" }
    linux          = { source = "labbs/linux", version = "1.3.0" }
    proxmox        = { source = "bpg/proxmox", version = "0.127.0" }
    pveguest       = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.15" }
    random         = { source = "hashicorp/random", version = ">= 3.9.1" }
    smtp2go        = { source = "registry.tf.infra.goodkind.io/goodkind/smtp2go", version = ">= 0.1.0" }
    vault          = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}
