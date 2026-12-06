locals {
  host = {
    name                    = "vp6670"
    site                    = "collingwood"
    management_interface    = "enp4s0"
    management_ipv4         = "10.230.0.253"
    management_ipv4_prefix  = 24
    management_ipv4_gateway = "10.230.0.1"
    management_ipv6         = "3d06:bad:b01:300::253"
    management_ipv6_prefix  = 64
    ssh_host_key            = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIODevOIi5BNnPpxX0Z+hAFi5zVm7Tnl6HMgVCE5fOiAJ"
    dns_servers             = ["45.90.28.0", "2a07:a8c0::7d:698e"]
    guest_prefix            = "3d06:bad:b01::"
    guest_prefix_length     = 64
    guest_port              = "enp2s0f0np0"
    guest_port_vfs          = 16
  }

  lxc = {
    tack_kafka  = { name = "tack-prod-001", vmid = 117, vf = 4, cores = 6, memory_mib = 24576, disk_gib = 300 }
    seaweedfs   = { name = "seaweedfs", vmid = 118, vf = 5, cores = 2, memory_mib = 4096, disk_gib = 200 }
    tack_data_1 = { name = "tack-data1", vmid = 120, vf = 6, cores = 4, memory_mib = 12288, disk_gib = 60 }
    tack_data_2 = { name = "tack-data2", vmid = 121, vf = 7, cores = 4, memory_mib = 12288, disk_gib = 60 }
    tack_data_3 = { name = "tack-data3", vmid = 122, vf = 8, cores = 4, memory_mib = 12288, disk_gib = 60 }
    tack_search = { name = "tack-search1", vmid = 125, vf = 10, cores = 2, memory_mib = 8192, disk_gib = 40 }
  }

  qemu = {
    tack_k3s_1 = { name = "tack-k3s-1", vmid = 124, vf = 0, cores = 4, memory_mib = 8192, disk_gib = 40 }
    tack_k3s_2 = { name = "tack-k3s-2", vmid = 127, vf = 9, cores = 4, memory_mib = 8192, disk_gib = 40 }
    tack_k3s_3 = { name = "tack-k3s-3", vmid = 128, vf = 1, cores = 4, memory_mib = 8192, disk_gib = 40 }
  }
}
