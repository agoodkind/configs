# This file defines Proxmox LXC template downloads and unprivileged containers that r640 provisions for storage guests.

resource "proxmox_download_file" "debian_lxc" {
  node_name          = local.host.name
  datastore_id       = local.guest_host.image_datastore
  content_type       = "vztmpl"
  file_name          = local.debian_lxc_template_file_name
  url                = local.debian_lxc_template_url
  checksum           = local.debian_lxc_template_sha512
  checksum_algorithm = "sha512"

  depends_on = [
    proxmox_storage_directory.local,
    proxmox_acl.node_access_network_user,
    proxmox_acl.node_access_network_token,
  ]
}

resource "proxmox_virtual_environment_container" "guest" {
  for_each      = local.inventory.lxc
  node_name     = local.host.name
  vm_id         = each.value.vmid
  tags          = [each.value.kind]
  started       = true
  start_on_boot = true
  unprivileged  = true

  initialization {
    hostname = each.value.name

    dns {
      domain  = local.guest_host.guest_domain
      servers = local.guest_host.dns_servers
    }

    ip_config {
      ipv4 {
        address = each.value.ipv4_cidr
        gateway = each.value.ipv4_gateway
      }

      ipv6 {
        address = each.value.cidr
        gateway = each.value.ipv6_gateway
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
    name        = local.guest_host.lxc_interface
    bridge      = lookup(each.value, "bridge", local.lookup_default)
    mac_address = each.value.mac
  }

  operating_system {
    template_file_id = proxmox_download_file.debian_lxc.id
    type             = "debian"
  }

  depends_on = [proxmox_storage_directory.local, proxmox_storage_zfspool.tier]

  lifecycle {
    ignore_changes = [operating_system]
  }
}
