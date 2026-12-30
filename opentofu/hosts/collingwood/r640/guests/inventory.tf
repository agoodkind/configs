# This file defines r640 guest inventory and host network identity fields that guest, cluster, storage, and DNS workspaces consume.

locals {
  host = {
    name                     = "r640"
    site                     = "collingwood"
    domain                   = "goodkind.io"
    guest_network            = "vmnet"
    management_network       = "management"
    dns_servers              = ["45.90.28.0", "2a07:a8c0::7d:698e"]
    dns64_servers            = ["2606:4700:4700::64", "2606:4700:4700::6400"]
    guest_ipv4_prefix_length = 24
    guest_prefix_length      = 64
    guest_ipv6_gateway       = "fe80::1"
    image_datastore          = "local"
    snippet_datastore        = "local"
  }

  guests = {
    tack-k3s-4       = { kind = "qemu", vmid = 141, guest_port = "eno1np0", vf = 0, cores = 4, memory_mib = 32768, disk_gib = 100, datastore_id = "ssd-warm", pool = "kubernetes", ipv6_only = true }
    tack-k3s-5       = { kind = "qemu", vmid = 142, guest_port = "eno1np0", vf = 1, cores = 4, memory_mib = 32768, disk_gib = 100, datastore_id = "ssd-warm", pool = "kubernetes", ipv6_only = true }
    tack-k3s-6       = { kind = "qemu", vmid = 143, guest_port = "eno2np1", vf = 0, cores = 4, memory_mib = 32768, disk_gib = 100, datastore_id = "ssd-warm", pool = "kubernetes", ipv6_only = true }
    storage-k3s-1    = { kind = "qemu", vmid = 144, guest_port = "eno1np0", vf = 2, cores = 2, memory_mib = 4096, disk_gib = 40, datastore_id = "ssd-warm", pool = "storage", ipv6_only = true }
    storage-k3s-2    = { kind = "qemu", vmid = 145, guest_port = "eno2np1", vf = 1, cores = 2, memory_mib = 4096, disk_gib = 40, datastore_id = "ssd-warm", pool = "storage", ipv6_only = true }
    monitoring-k3s-1 = { kind = "qemu", vmid = 146, guest_port = "eno2np1", vf = 2, cores = 4, memory_mib = 16384, disk_gib = 150, datastore_id = "ssd-warm", pool = "monitoring", ipv6_only = true }
  }

  mac_prefix            = "bc:24:11:00"
  lxc_interface         = "eth0"
  proxmox_api_port      = 8006
  vf_drivers            = { qemu = "vfio-pci" }
  guest_kinds           = { lxc = "lxc", qemu = "qemu" }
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
    ipv6_prefix     = "%s::"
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
