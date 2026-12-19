# This file defines vp6670 host settings and guest inventory records that OpenTofu workspaces use to provision Proxmox guests consistently.

locals {
  host = {
    name                    = "vp6670"
    site                    = "collingwood"
    domain                  = "goodkind.io"
    guest_network           = "vmnet"
    management_network      = "management"
    management_interface    = "enp4s0"
    management_ipv4         = "10.230.0.253"
    management_ipv4_prefix  = 24
    management_ipv4_gateway = "10.230.0.1"
    management_ipv6         = "3d06:bad:b01:300::253"
    management_ipv6_prefix  = 64
    ssh_host_key            = "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBI5I0UlTfOw/6C/GKQDZhpMfcJHqyYprHNdfoWLpA6+syVaOXE6fdIexvprwDPZhclHENIpy4n8drXtyXaxtnBsQ7EQR7uGsBDexW+pLYdDu8OQtUsqBQZXaa26Ts4YEew=="
    dns_servers             = ["45.90.28.0", "2a07:a8c0::7d:698e"]
    guest_prefix            = "3d06:bad:b01::"
    guest_prefix_length     = 64
    guest_port              = "enp2s0f0np0"
    guest_port_vfs          = 16
  }

  guests = {
    tack-prod-001       = { kind = "lxc", vmid = 117, vf = 4, cores = 4, memory_mib = 5632, disk_gib = 300 }
    seaweedfs           = { kind = "lxc", vmid = 118, vf = 5, cores = 1, memory_mib = 2304, disk_gib = 200 }
    tack-data1          = { kind = "lxc", vmid = 120, vf = 6, cores = 3, memory_mib = 4096, disk_gib = 70 }
    tack-data2          = { kind = "lxc", vmid = 121, vf = 7, cores = 2, memory_mib = 4096, disk_gib = 70 }
    tack-data3          = { kind = "lxc", vmid = 122, vf = 8, cores = 3, memory_mib = 4096, disk_gib = 60 }
    tack-search1        = { kind = "lxc", vmid = 125, vf = 10, cores = 2, memory_mib = 6400, disk_gib = 40 }
    tack-k3s-1          = { kind = "qemu", vmid = 124, vf = 0, cores = 4, memory_mib = 10240, disk_gib = 120 }
    tack-k3s-2          = { kind = "qemu", vmid = 127, vf = 9, cores = 4, memory_mib = 10240, disk_gib = 120 }
    tack-k3s-3          = { kind = "qemu", vmid = 128, vf = 1, cores = 4, memory_mib = 10240, disk_gib = 120 }
    terrakube           = { kind = "qemu", vmid = 126, vf = 3, cores = 2, memory_mib = 6144, disk_gib = 40 }
    onepassword-connect = { kind = "qemu", vmid = 129, vf = 11, cores = 2, memory_mib = 2048, disk_gib = 20 }
    infra-k3s-2         = { kind = "qemu", vmid = 130, vf = 12, cores = 2, memory_mib = 6144, disk_gib = 40 }
  }
}
