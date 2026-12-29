# This file defines r640 guest inventory and host network identity fields that guest, cluster, storage, and DNS workspaces consume.

locals {
  host = {
    name                     = "r640"
    site                     = "collingwood"
    domain                   = "goodkind.io"
    guest_network            = "vmnet"
    management_network       = "management"
    dns_servers              = ["45.90.28.0", "2a07:a8c0::7d:698e"]
    guest_ipv4_cidr          = "10.230.0.0/24"
    guest_ipv4_prefix_length = 24
    guest_ipv4_gateway       = "10.230.0.1"
    guest_prefix             = "3d06:bad:b01::"
    guest_prefix_length      = 64
    guest_ipv6_gateway       = "fe80::1"
    image_datastore          = "local"
    snippet_datastore        = "local"
  }

  guests = {
    seaweedfs-r640 = { kind = "lxc", vmid = 140, cores = 2, memory_mib = 4096, disk_gib = 16000, datastore_id = "hdd-cold", bridge = "vmbr0" }
    tack-k3s-4     = { kind = "qemu", vmid = 141, cores = 4, memory_mib = 32768, disk_gib = 100, datastore_id = "ssd-warm", bridge = "vmbr0" }
    tack-k3s-5     = { kind = "qemu", vmid = 142, cores = 4, memory_mib = 32768, disk_gib = 100, datastore_id = "ssd-warm", bridge = "vmbr0" }
    tack-k3s-6     = { kind = "qemu", vmid = 143, cores = 4, memory_mib = 32768, disk_gib = 100, datastore_id = "ssd-warm", bridge = "vmbr0" }
    storage-k3s-1  = { kind = "qemu", vmid = 144, cores = 2, memory_mib = 4096, disk_gib = 40, datastore_id = "ssd-warm", bridge = "vmbr0" }
    storage-k3s-2  = { kind = "qemu", vmid = 145, cores = 2, memory_mib = 4096, disk_gib = 40, datastore_id = "ssd-warm", bridge = "vmbr0" }
  }

  mac_prefix       = "bc:24:11:00"
  lxc_interface    = "eth0"
  proxmox_api_port = 8006
  guest_kinds      = { lxc = "lxc", qemu = "qemu" }
  guest_null       = null
  guest_formats = {
    domain          = "%s.%s.%s"
    fqdn            = "pve.%s.%s"
    vault           = "proxmox_%s"
    api_endpoint    = "https://%s:%d"
    vmid            = "%04d"
    mac_suffix      = "%s:%s"
    mac             = "%s:%s"
    import_id       = "%s/%d"
    address         = "%s%d"
    cidr            = "%s/%d"
    hostname        = "%s.%s"
    network_snippet = "%s-network.yaml"
    mail_user       = "host-%s"
    mail_from       = "%s-mailer@%s"
    route           = "%s/128"
    dot             = "."
    dash            = "-"
    pair_start      = 0
    pair_len        = 2
    pair_next       = 2
  }
}
