# This file defines p8z68 host settings and Suburban guest records that OpenTofu workspaces use to provision Proxmox guests consistently.

locals {
  mac_prefix             = "bc:24:11:04"
  vmid_digit_count       = 4
  lxc_interface          = "eth0"
  proxmox_api_port       = 8006
  management_fqdn_prefix = "pve"
  public_pve_subdomain   = "infra"
  global_id_format       = "%s-%s-%d"
  public_pve_fqdn_format = "%s-pve.%s.%s"
  network_snippet_suffix = "-network.yaml"
  mail_username_prefix   = "host-"
  mail_from_suffix       = "-mailer"
  dot_separator          = "."
  hyphen_separator       = "-"
  colon_separator        = ":"
  slash_separator        = "/"
  at_separator           = "@"
  space_separator        = " "
  https_prefix           = "https://"
  ipv6_open_bracket      = "["
  ipv6_close_bracket     = "]"
  lxc_kind               = "lxc"
  qemu_kind              = "qemu"
  lxc_network_snippet    = null
  guest_null             = null
  ipv6_only_false_key    = "false"
  ipv6_only_true_key     = "true"
  default_wait_for_ipv4  = true
  wait_for_ipv4_by_mode = {
    "false" = true
    "true"  = false
  }
  mac_octet_offset_first   = 0
  mac_octet_offset_second  = 2
  mac_octet_digits         = 2
  route_host_prefix_length = 128
  vmid_format_prefix       = "%0"
  vmid_format_suffix       = "d"
  hosts_ipv4_match_prefix  = "^[0-9.]+[[:space:]].*[[:space:]]"
  hosts_ipv6_match_prefix  = "^[0-9a-f:]+[[:space:]].*[[:space:]]"
  hosts_match_suffix       = "$"
  sysctl_dir_prefix        = "/etc/sysctl.d/99-"
  sysctl_file_suffix       = ".conf"

  sysctl_entries = {
    ipv4_forwarding = {
      name     = "net.ipv4.ip_forward"
      value    = "1"
      filename = "net-ipv4-ip_forward"
    }
    ipv6_all_forwarding = {
      name     = "net.ipv6.conf.all.forwarding"
      value    = "1"
      filename = "net-ipv6-conf-all-forwarding"
    }
    ipv6_default_forwarding = {
      name     = "net.ipv6.conf.default.forwarding"
      value    = "1"
      filename = "net-ipv6-conf-default-forwarding"
    }
    ipv6_default_accept_ra = {
      name     = "net.ipv6.conf.default.accept_ra"
      value    = "0"
      filename = "net-ipv6-conf-default-accept_ra"
    }
    ipv6_default_autoconf = {
      name     = "net.ipv6.conf.default.autoconf"
      value    = "0"
      filename = "net-ipv6-conf-default-autoconf"
    }
    ipv6_default_accept_ra_defrtr = {
      name     = "net.ipv6.conf.default.accept_ra_defrtr"
      value    = "0"
      filename = "net-ipv6-conf-default-accept_ra_defrtr"
    }
    ipv6_vmbr0_accept_ra_defrtr = {
      name     = "net.ipv6.conf.vmbr0.accept_ra_defrtr"
      value    = "1"
      filename = "net-ipv6-conf-vmbr0-accept_ra_defrtr"
    }
    ipv6_vmbr1_accept_dad = {
      name     = "net.ipv6.conf.vmbr1.accept_dad"
      value    = "0"
      filename = "net-ipv6-conf-vmbr1-accept_dad"
    }
    vm_max_map_count = {
      name     = "vm.max_map_count"
      value    = "262144"
      filename = "vm-max_map_count"
    }
  }

  host = {
    name           = "p8z68"
    proxmox_node   = "p8z68"
    instance_index = 1
    # Changing this provider key would replace existing guest resources.
    pveguest_node_key        = "hypervisor"
    vault                    = "proxmox_p8z68_v_lx"
    site                     = "suburban"
    domain                   = "goodkind.io"
    guest_network            = "vmnet"
    guest_bridge             = "vmnet"
    guest_ipv4_cidr          = "10.240.1.0/24"
    guest_ipv4_prefix_length = 24
    guest_ipv4_gateway       = "10.240.1.254"
    guest_prefix             = "3d06:bad:b01:201::"
    guest_prefix_length      = 64
    guest_ipv6_gateway       = "3d06:bad:b01:201::254"
    management_network       = "management"
    management_interface     = "vmbr1"
    management_ipv4          = "10.240.0.1"
    management_ipv4_prefix   = 24
    management_ipv6          = "3d06:bad:b01:200::1"
    management_ipv6_prefix   = 64
    ssh_host_key             = "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBDYly+YudbJH20zzDOycUVbN+slPUF1DACTfyId4WZY/NLaYS7eCFB2lsO8KmBvM1swIgeXE8JxR/08dgnYjwqDI8c3h4gtiLTnb4EL3GKwNvGfdiWeybCMn5+zB2V6EQA=="
    dns_servers              = ["2a07:a8c0::7d:698e", "2a07:a8c1::7d:698e", "45.90.28.87", "45.90.30.87"]
    dns64_servers            = ["2606:4700:4700::64", "2606:4700:4700::6400"]
    datastore_id             = "local-zfs"
    image_datastore          = "local"
    snippet_datastore        = "local"
  }

  guests = {
    clyde            = { kind = "lxc", vmid = 224, cores = 1, memory_mib = 512, disk_gib = 4, pool = null, ipv6_only = false }
    tack-qa-k3s-1    = { kind = "qemu", vmid = 225, cores = 2, memory_mib = 7168, disk_gib = 80, pool = "kubernetes", ipv6_only = false }
    tack-qa-k3s-2    = { kind = "qemu", vmid = 226, cores = 2, memory_mib = 7168, disk_gib = 80, pool = "kubernetes", ipv6_only = false }
    tack-qa-k3s-3    = { kind = "qemu", vmid = 227, cores = 2, memory_mib = 7168, disk_gib = 80, pool = "kubernetes", ipv6_only = false }
    storage-qa-k3s-1 = { kind = "qemu", vmid = 228, cores = 2, memory_mib = 3072, disk_gib = 20, pool = "storage", ipv6_only = true }
  }
}
