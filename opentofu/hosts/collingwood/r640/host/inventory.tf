# This file defines r640 hypervisor networking, SSH host key, and physical port settings that OpenTofu uses to configure Proxmox host hardware.

locals {
  host = {
    name                   = "r640"
    site                   = "collingwood"
    instance_index         = 1
    domain                 = "goodkind.io"
    guest_network          = "vmnet"
    management_network     = "management"
    management_interface   = "enp216s0f0"
    management_ipv4_host   = 252
    management_ipv4_prefix = 24
    management_ipv6_host   = "f252"
    management_ipv6_prefix = 64
    idrac_ipv6_host        = "e252"
    ssh_host_key           = "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBMJRs7lIiylIzZ2+1SihP3pHpxs0xak717ectbipywdfnzfmKmsn978AIeaveamQ6BKchRKGfJRbYmL7bK8WBPbSnuwdGvZsY8HAapyeqAwiXTVnsfO+IxQNVPPSrfQKnw=="
    dns_servers            = ["45.90.28.0", "2a07:a8c0::7d:698e"]
    guest_ports            = ["eno1np0", "eno2np1"]
    guest_port_vfs         = 16
  }

  host_lxc_interface    = "eth0"
  host_proxmox_api_port = 8006
  host_formats = {
    domain                = "%s.%s.%s"
    fqdn                  = "pve.%s.%s"
    idrac_fqdn            = "idrac.%s.%s"
    global_id             = "%s-%s-%d"
    public_pve_fqdn       = "%s-pve.infra.%s"
    public_idrac_fqdn     = "%s-idrac.infra.%s"
    vault                 = "proxmox_%s_%s_%d"
    api_endpoint          = "https://%s:%d"
    cidr                  = "%s/%d"
    ipv6_host             = "%s::%s"
    resource_id           = "%s:%s"
    hosts_line            = "%s %s %s"
    ipv4_match            = "^[0-9.]+[[:space:]].*[[:space:]]%s$"
    ipv6_match            = "^[0-9a-f:]+[[:space:]].*[[:space:]]%s$"
    guest_port_sysctl_key = "guest_port_%s_ipv6"
    guest_port_sys        = "net.ipv6.conf.%s.disable_ipv6"
    guest_port_cfg        = "/etc/sysctl.d/99-%s-guest-port-%s.conf"
    ipv4_fwd_cfg          = "/etc/sysctl.d/99-%s-net-ipv4-ip_forward.conf"
    ipv6_fwd_cfg          = "/etc/sysctl.d/99-%s-net-ipv6-conf-all-forwarding.conf"
  }
  host_sysctl_defaults = {
    disabled        = "0"
    enabled         = "1"
    ipv4_forwarding = "net.ipv4.ip_forward"
    ipv6_forwarding = "net.ipv6.conf.all.forwarding"
  }
}
