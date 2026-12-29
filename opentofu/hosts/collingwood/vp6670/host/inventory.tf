# This file defines vp6670 hypervisor networking, SSH host key, and physical port settings that OpenTofu uses to configure Proxmox host hardware.

locals {
  host = {
    name                    = "vp6670"
    site                    = "collingwood"
    instance_index          = 1
    domain                  = "goodkind.io"
    guest_network           = "vmnet"
    management_network      = "management"
    management_interface    = "enp4s0"
    management_ipv4         = "10.230.0.253"
    management_ipv4_prefix  = 24
    management_ipv4_gateway = "10.230.0.1"
    management_ipv6         = "3d06:bad:b01:300::f253"
    management_ipv6_prefix  = 64
    ssh_host_key            = "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBI5I0UlTfOw/6C/GKQDZhpMfcJHqyYprHNdfoWLpA6+syVaOXE6fdIexvprwDPZhclHENIpy4n8drXtyXaxtnBsQ7EQR7uGsBDexW+pLYdDu8OQtUsqBQZXaa26Ts4YEew=="
    dns_servers             = ["45.90.28.0", "2a07:a8c0::7d:698e"]
    guest_port              = "enp2s0f0np0"
    secondary_guest_port    = "enp2s0f1np1"
    guest_ports             = ["enp2s0f0np0", "enp2s0f1np1"]
    guest_port_vfs          = 16
  }

  host_lxc_interface    = "eth0"
  host_proxmox_api_port = 8006
  host_formats = {
    domain                   = "%s.%s.%s"
    fqdn                     = "pve.%s.%s"
    global_id                = "%s-%s-%d"
    public_pve_fqdn          = "%s-pve.infra.%s"
    vault                    = "proxmox_%s"
    api_endpoint             = "https://%s:%d"
    cidr                     = "%s/%d"
    resource_id              = "%s:%s"
    hosts_line               = "%s %s %s"
    ipv4_match               = "^[0-9.]+[[:space:]].*[[:space:]]%s$"
    ipv6_match               = "^[0-9a-f:]+[[:space:]].*[[:space:]]%s$"
    guest_port_sys           = "net.ipv6.conf.%s.disable_ipv6"
    guest_port_cfg           = "/etc/sysctl.d/99-%s-guest-port.conf"
    secondary_guest_port_cfg = "/etc/sysctl.d/99-%s-guest-port-%s.conf"
    ipv4_fwd_cfg             = "/etc/sysctl.d/99-%s-net-ipv4-ip_forward.conf"
    ipv6_fwd_cfg             = "/etc/sysctl.d/99-%s-net-ipv6-conf-all-forwarding.conf"
  }
  host_sysctl_defaults = {
    disabled        = "0"
    enabled         = "1"
    ipv4_forwarding = "net.ipv4.ip_forward"
    ipv6_forwarding = "net.ipv6.conf.all.forwarding"
  }
}
