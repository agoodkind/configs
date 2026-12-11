module "config" {
  source = "../../configuration/hosts/suburban"
}

resource "proxmox_network_linux_bridge" "trunk_suburban" {
  node_name = "hypervisor"
  name      = module.config.bridges.trunk_suburban
  comment   = "Suburban guest VLAN trunk"

  vlan_aware = true
  vids       = "64 100 200 300"
  autostart  = true

  address = "${local.service_mapping.vmbrtrunk_suburban.ipv4}/24"

  lifecycle {
    prevent_destroy = true
  }
}

resource "proxmox_network_linux_bridge" "vm_management_suburban" {
  node_name = "hypervisor"
  name      = module.config.bridges.vm_management_suburban

  autostart = true
  address   = "${local.service_mapping.vmbr1_suburban.ipv4}/24"
  address6  = "fe80::1/64"

  lifecycle {
    prevent_destroy = true
  }
}

resource "proxmox_network_linux_vlan" "trunk_vlan_100_suburban" {
  node_name = "hypervisor"
  name      = "${module.config.bridges.trunk_suburban}.100"

  autostart = true
  address   = "10.240.1.5/24"

  depends_on = [
    proxmox_network_linux_bridge.trunk_suburban,
  ]

  lifecycle {
    prevent_destroy = true
  }
}

variable "service_mapping" { type = object({
  vmbrtrunk_suburban = object({
    ipv4 = string
  })
  vmbr1_suburban = object({
    ipv4 = string
  })
}) }


locals { service_mapping = var.service_mapping }

terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.106.0"

    }
  }
}
