# This file defines vp6670 guest inventory and host identity fields that guest, cluster, storage, and edge workspaces consume.

locals {
  host = {
    name                     = "vp6670"
    site                     = "collingwood"
    domain                   = "goodkind.io"
    guest_network            = "vmnet"
    management_network       = "management"
    dns_servers              = ["45.90.28.0", "2a07:a8c0::7d:698e"]
    dns64_servers            = ["2606:4700:4700::64", "2606:4700:4700::6400"]
    guest_ipv4_cidr          = "10.230.0.0/24"
    guest_ipv4_prefix_length = 24
    guest_ipv4_gateway       = "10.230.0.1"
    guest_prefix             = "3d06:bad:b01::"
    guest_prefix_length      = 64
    guest_ipv6_gateway       = "fe80::1"
  }

  guests = {
    tack-k3s-1    = { kind = "qemu", vmid = 124, guest_port = "enp2s0f0np0", vf = 0, cores = 4, memory_mib = 14336, disk_gib = 120, pool = "kubernetes", ipv6_only = false }
    tack-k3s-2    = { kind = "qemu", vmid = 127, guest_port = "enp2s0f0np0", vf = 9, cores = 4, memory_mib = 14336, disk_gib = 120, pool = "kubernetes", ipv6_only = false }
    tack-k3s-3    = { kind = "qemu", vmid = 128, guest_port = "enp2s0f1np1", vf = 1, cores = 4, memory_mib = 14336, disk_gib = 120, pool = "kubernetes", ipv6_only = false }
    storage-k3s-3 = { kind = "qemu", vmid = 132, guest_port = "enp2s0f1np1", vf = 14, cores = 2, memory_mib = 2048, disk_gib = 20, pool = "storage", ipv6_only = true }
  }

  mac_prefix            = "bc:24:11:00"
  proxmox_api_port      = 8006
  vf_drivers            = { qemu = "vfio-pci" }
  guest_kinds           = { qemu = "qemu" }
  guest_null            = null
  ipv6_only_false_key   = "false"
  ipv6_only_true_key    = "true"
  default_wait_for_ipv4 = true
  wait_for_ipv4_by_mode = {
    "false" = true
    "true"  = false
  }
  netplan_version       = 2
  netplan_renderer      = "networkd"
  netplan_interface     = "eth0"
  netplan_dhcp4         = false
  netplan_accept_ra     = false
  netplan_default_route = "default"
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
