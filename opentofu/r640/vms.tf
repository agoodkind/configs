# This file defines cloud image downloads, netplan snippets, and guest networking resources that r640 provisions for virtual machines.

resource "proxmox_download_file" "debian" {
  node_name          = local.host.name
  datastore_id       = local.guest_host.image_datastore
  content_type       = "import"
  file_name          = local.debian_cloud_image_file_name
  url                = local.debian_cloud_image_url
  checksum           = local.debian_cloud_image_sha512
  checksum_algorithm = "sha512"

  depends_on = [
    proxmox_storage_directory.local,
    proxmox_acl.node_access_network_user,
    proxmox_acl.node_access_network_token,
  ]
}

resource "proxmox_virtual_environment_file" "vm_network" {
  for_each     = local.inventory.qemu
  node_name    = local.host.name
  datastore_id = local.guest_host.snippet_datastore
  content_type = "snippets"

  source_raw {
    file_name = each.value.network_snippet
    data = yamlencode({
      version  = 2
      renderer = "networkd"
      ethernets = {
        eth0 = {
          match       = { macaddress = each.value.mac }
          set-name    = "eth0"
          dhcp4       = false
          accept-ra   = true
          addresses   = [each.value.ipv4_cidr, each.value.cidr]
          routes      = [{ to = "default", via = each.value.ipv4_gateway }]
          nameservers = { addresses = local.guest_host.dns_servers }
        }
      }
    })
  }

  depends_on = [
    proxmox_storage_directory.local,
    proxmox_acl.node_access_network_user,
    proxmox_acl.node_access_network_token,
  ]
}

resource "pveguest_network_interface" "vm_eth0" {
  for_each    = local.inventory.qemu
  node        = local.host.name
  vmid        = each.value.vmid
  kind        = each.value.kind
  backend     = "netplan"
  name        = "eth0"
  mac         = each.value.mac
  phase       = "active"
  dhcp4       = false
  slaac       = true
  addresses   = [each.value.ipv4_cidr, each.value.cidr]
  gateway4    = each.value.ipv4_gateway
  dns_servers = local.guest_host.dns_servers
  depends_on  = [module.vm, module.base]
}

resource "pveguest_systemd_unit" "networkd_wait_online" {
  for_each   = local.inventory.qemu
  node       = local.host.name
  vmid       = each.value.vmid
  kind       = each.value.kind
  name       = "systemd-networkd-wait-online.service"
  enabled    = false
  active     = false
  masked     = true
  depends_on = [module.vm]
}
