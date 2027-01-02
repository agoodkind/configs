# This file defines xr11 hypervisor networking, SSH host key, and physical port settings that OpenTofu uses to configure Proxmox host hardware.

locals {
  host = {
    name                   = "xr11"
    site                   = "collingwood"
    instance_index         = 1
    domain                 = "goodkind.io"
    guest_network          = "vmnet"
    management_network     = "management"
    management_interface   = "ens1f1"
    management_ipv4_host   = 254
    management_ipv4_prefix = 24
    management_ipv6_host   = "f254"
    management_ipv6_prefix = 64
    idrac_ipv6_host        = "e254"
    ssh_host_key           = "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBLxT3NxyMdVWMYYKWYQSrSNryE0yPqSdvV8O9oOSXvSjFWftjqBv4yr+ZaGRjp2WJDfg3GzNAMyEYVgXH0y8XhzBoOE4XauBL6scKePGK9d2U6LcKx9/q2BsqN1UeZa1YA=="
    dns_servers            = ["45.90.28.0", "2a07:a8c0::7d:698e"]
  }

  host_lxc_interface    = "eth0"
  host_proxmox_api_port = 8006
  host_formats = {
    domain            = "%s.%s.%s"
    fqdn              = "pve.%s.%s"
    idrac_fqdn        = "idrac.%s.%s"
    global_id         = "%s-%s-%d"
    public_pve_fqdn   = "%s-pve.infra.%s"
    public_idrac_fqdn = "%s-idrac.infra.%s"
    vault             = "proxmox_%s_%s_%d"
    api_endpoint      = "https://%s:%d"
    cidr              = "%s/%d"
    ipv6_host         = "%s::%s"
    resource_id       = "%s:%s"
    hosts_line        = "%s %s %s"
    ipv4_match        = "^[0-9.]+[[:space:]].*[[:space:]]%s$"
    ipv6_match        = "^[0-9a-f:]+[[:space:]].*[[:space:]]%s$"
    ipv4_fwd_cfg      = "/etc/sysctl.d/99-%s-net-ipv4-ip_forward.conf"
    ipv6_fwd_cfg      = "/etc/sysctl.d/99-%s-net-ipv6-conf-all-forwarding.conf"
  }
  host_sysctl_defaults = {
    disabled        = "0"
    ipv4_forwarding = "net.ipv4.ip_forward"
    ipv6_forwarding = "net.ipv6.conf.all.forwarding"
  }
}
