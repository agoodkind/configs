# This file defines Proxmox LXC containers that suburban/host provisions on Suburban hypervisor for Clyde and QA services.

resource "proxmox_virtual_environment_container" "guest" {
  provider      = proxmox.suburban
  for_each      = module.inventory.lxc
  node_name     = module.inventory.host.proxmox_node
  vm_id         = each.value.vmid
  tags          = [each.value.kind]
  started       = true
  start_on_boot = true
  unprivileged  = true

  initialization {
    hostname = each.value.name

    dns {
      domain  = module.inventory.host.guest_domain
      servers = module.inventory.host.dns_servers
    }

    ip_config {
      ipv4 {
        address = each.value.ipv4_cidr
        gateway = module.inventory.host.guest_ipv4_gateway
      }

      ipv6 {
        address = each.value.cidr
        gateway = each.value.gateway
      }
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
    datastore_id  = each.value.datastore_id
    size          = each.value.disk_gib
    mount_options = ["discard"]
  }

  network_interface {
    name        = module.inventory.host.lxc_interface
    bridge      = each.value.bridge
    mac_address = each.value.mac
  }

  operating_system {
    template_file_id = local.lxc_template_file_id
    type             = "debian"
  }

  depends_on = [proxmox_sdn_applier.suburban, proxmox_storage_directory.local]

  lifecycle {
    ignore_changes = [operating_system]
  }
}
