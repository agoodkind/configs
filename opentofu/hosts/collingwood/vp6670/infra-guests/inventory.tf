# This file defines infra virtual machine inventory that vp6670-infra and control-plane cluster workspaces consume to separate infrastructure guests from workload guests.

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
    infra-k3s-1 = { kind = "qemu", vmid = 129, guest_port = "enp2s0f1np1", vf = 11, cores = 2, memory_mib = 2048, disk_gib = 20, pool = "control-plane", ipv6_only = true }
    infra-k3s-2 = { kind = "qemu", vmid = 130, guest_port = "enp2s0f0np0", vf = 12, cores = 2, memory_mib = 6144, disk_gib = 40, pool = "control-plane", ipv6_only = true }
    infra-k3s-3 = { kind = "qemu", vmid = 131, guest_port = "enp2s0f0np0", vf = 13, cores = 4, memory_mib = 8192, disk_gib = 40, pool = "control-plane", ipv6_only = true }
  }

  mac_prefix            = "bc:24:11:00"
  proxmox_api_port      = 8006
  vf_driver             = "vfio-pci"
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
