terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox  = { source = "bpg/proxmox", version = "0.116.0" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
  }
}

module "contracts" {
  source = "../../modules/contracts"
}

locals {
  inventory    = yamldecode(file("${path.module}/../../inventory.yaml"))
  api_endpoint = "https://${join(".", [local.inventory.host.endpoint, local.inventory.host.name, local.inventory.host.network, local.inventory.site, local.inventory.domain])}:8006"
  api_token    = "${module.contracts.proxmox_token_principal}=${var.vault_proxmox_token_secret}"
  containers   = local.inventory.containers["seaweedfs/prod"]
}

provider "proxmox" {
  endpoint  = local.api_endpoint
  api_token = local.api_token
  insecure  = true
}

provider "pveguest" {
  nodes = { (local.inventory.host.name) = {
    endpoint  = local.api_endpoint
    api_token = local.api_token
    insecure  = true
  } }
}

variable "vault_proxmox_token_secret" {
  description = "Secret of the Proxmox API token for the hypervisor"
  type        = string
  sensitive   = true
}

variable "vault_tofu_state_passphrase" {
  description = "Passphrase that encrypts the OpenTofu state and plan files"
  type        = string
  sensitive   = true
}

resource "proxmox_virtual_environment_container" "guest" {
  for_each = local.containers

  node_name     = local.inventory.host.name
  vm_id         = each.value.vmid
  tags          = each.value.tags
  started       = true
  start_on_boot = true
  unprivileged  = true

  initialization {
    hostname = each.key
    dns {
      domain = join(".", [local.inventory.host.guest_network, local.inventory.site, local.inventory.domain])
    }
  }

  features {
    nesting = true
  }

  cpu {
    cores = each.value.cores
  }

  memory {
    dedicated = each.value.memory_mib
  }

  disk {
    datastore_id  = local.inventory.host.guest_datastore
    size          = each.value.disk_gib
    mount_options = each.value.mount_options
  }

  operating_system {
    template_file_id = "storage:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
    type             = "debian"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [operating_system[0].template_file_id]
  }
}

resource "pveguest_container_options" "guest" {
  for_each = proxmox_virtual_environment_container.guest

  node    = local.inventory.host.name
  vmid    = each.value.vm_id
  options = { hostnic0 = "link=${local.inventory.host.container_link_prefix}${each.value.vm_id},name=eth0" }
}

resource "pveguest_network_interface" "guest" {
  for_each = pveguest_container_options.guest

  node        = local.inventory.host.name
  vmid        = each.value.vmid
  kind        = "lxc"
  backend     = "ifupdown"
  name        = "eth0"
  mac         = local.containers[each.key].mac
  phase       = "active"
  dhcp4       = true
  slaac       = true
  addresses   = [local.containers[each.key].ipv6_cidr]
  dns_servers = local.inventory.host.dns_servers
}
