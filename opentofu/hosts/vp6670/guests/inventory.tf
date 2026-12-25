# This file defines vp6670 guest inventory and host identity fields that guest, cluster, storage, and edge workspaces consume.

locals {
  host = {
    name                     = "vp6670"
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
  }

  guests = {
    seaweedfs           = { kind = "lxc", vmid = 118, vf = 5, cores = 1, memory_mib = 2304, disk_gib = 200 }
    tack-k3s-1          = { kind = "qemu", vmid = 124, vf = 0, cores = 4, memory_mib = 14336, disk_gib = 120 }
    tack-k3s-2          = { kind = "qemu", vmid = 127, vf = 9, cores = 4, memory_mib = 14336, disk_gib = 120 }
    tack-k3s-3          = { kind = "qemu", vmid = 128, vf = 1, cores = 4, memory_mib = 14336, disk_gib = 120 }
    onepassword-connect = { kind = "qemu", vmid = 129, vf = 11, cores = 2, memory_mib = 2048, disk_gib = 20 }
    infra-k3s-2         = { kind = "qemu", vmid = 130, vf = 12, cores = 2, memory_mib = 6144, disk_gib = 40 }
  }

  mac_prefix       = "bc:24:11:00"
  vf_link_prefix   = "vfct"
  lxc_interface    = "eth0"
  proxmox_api_port = 8006
  vf_drivers       = { lxc = "iavf", qemu = "vfio-pci" }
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
    vf_link         = "%s%d"
    hostnic         = "link=%s,name=%s"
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
