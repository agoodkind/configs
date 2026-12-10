terraform {
  required_version = ">= 1.11"
  required_providers {
    http        = { source = "hashicorp/http", version = ">= 3.0" }
    linux       = { source = "labbs/linux", version = "1.3.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    proxmox     = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest    = { source = "dashboard.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
    remote      = { source = "tenstad/remote", version = ">= 0.2.1" }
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
    private_key = ephemeral.onepassword_item.deployment_ssh_key.private_key_openssh
  }
}

provider "pveguest" {
  nodes = { (local.host.name) = {
    endpoint  = local.host.api_endpoint
    api_token = local.api_token
    insecure  = true
  } }
  smtp2go_api_key = data.onepassword_item.smtp2go_api_key.password
}

provider "linux" {
  ssh = {
    host        = local.host.management_fqdn
    host_key    = local.host.ssh_host_key
    agent       = false
    private_key = ephemeral.onepassword_item.deployment_ssh_key.private_key_openssh
  }
}
