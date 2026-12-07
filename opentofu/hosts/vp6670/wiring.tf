locals {
  mac_prefix       = "bc:24:11:00"                       # Guest MAC prefix.
  vmid_digit_count = 4                                   # VMID digits in MAC.
  vf_link_prefix   = "vfct"                              # LXC VF link prefix.
  lxc_interface    = "eth0"                              # LXC interface name.
  proxmox_api_port = 8006                                # Proxmox API port.
  vf_drivers       = { lxc = "iavf", qemu = "vfio-pci" } # VF driver per kind.
}

locals {
  guest_domain      = "${local.host.guest_network}.${local.host.site}.${local.host.domain}"
  management_domain = "${local.host.management_network}.${local.host.site}.${local.host.domain}"
  management_fqdn   = "pve.${local.host.name}.${local.management_domain}"

  vmid_digits = {
    for name, guest in local.guests : name => format("%0${local.vmid_digit_count}d", guest.vmid)
  }
  mac_suffixes = {
    for name, digits in local.vmid_digits : name => "${substr(digits, 0, 2)}:${substr(digits, 2, 2)}"
  }
  addresses = {
    for name, guest in local.guests : name => "${local.host.guest_prefix}${guest.vmid}"
  }
  hostnames = {
    for name, guest in local.guests : name => "${name}.${local.guest_domain}"
  }
  vf_links = {
    for name, guest in local.guests : name => "${local.vf_link_prefix}${guest.vmid}"
  }

  derived = {
    for name, guest in local.guests : name => merge(guest, {
      name            = name
      node            = local.host.name
      import_id       = "${local.host.name}/${guest.vmid}"
      address         = local.addresses[name]
      cidr            = "${local.addresses[name]}/${local.host.guest_prefix_length}"
      hostname        = local.hostnames[name]
      mac             = "${local.mac_prefix}:${local.mac_suffixes[name]}"
      vf_driver       = local.vf_drivers[guest.kind]
      vf_link         = guest.kind == "lxc" ? local.vf_links[name] : null
      hostnic         = guest.kind == "lxc" ? "link=${local.vf_links[name]},name=${local.lxc_interface}" : null
      network_snippet = guest.kind == "qemu" ? "${name}-network.yaml" : null
      mail_username   = "host-${replace(local.hostnames[name], ".", "-")}"
      mail_from       = "${name}-mailer@${local.host.domain}"
    })
  }
  lxc  = { for name, guest in local.derived : name => guest if guest.kind == "lxc" }
  qemu = { for name, guest in local.derived : name => guest if guest.kind == "qemu" }
}

output "host" {
  value = merge(local.host, {
    vault                   = "proxmox-${local.host.name}"
    guest_domain            = local.guest_domain
    management_domain       = local.management_domain
    management_fqdn         = local.management_fqdn
    api_endpoint            = "https://${local.management_fqdn}:${local.proxmox_api_port}"
    lxc_interface           = local.lxc_interface
    management_ipv4_cidr    = "${local.host.management_ipv4}/${local.host.management_ipv4_prefix}"
    management_ipv6_cidr    = "${local.host.management_ipv6}/${local.host.management_ipv6_prefix}"
    management_interface_id = "${local.host.name}/${local.host.management_interface}"
    guest_port_id           = "${local.host.name}/${local.host.guest_port}"
    hosts_entries = {
      ipv4 = {
        line  = "${local.host.management_ipv4} ${local.management_fqdn} ${local.host.name}"
        match = "^[0-9.]+[[:space:]].*[[:space:]]${local.host.name}$"
      }
      ipv6 = {
        line  = "${local.host.management_ipv6} ${local.management_fqdn} ${local.host.name}"
        match = "^[0-9a-f:]+[[:space:]].*[[:space:]]${local.host.name}$"
      }
    }
    sysctls = {
      guest_port_ipv6 = {
        name  = "net.ipv6.conf.${local.host.guest_port}.disable_ipv6"
        value = "1"
        file  = "/etc/sysctl.d/99-${local.host.name}-guest-port.conf"
      }
      ipv4_forwarding = {
        name  = "net.ipv4.ip_forward"
        value = "0"
        file  = "/etc/sysctl.d/99-${local.host.name}-net-ipv4-ip_forward.conf"
      }
      ipv6_forwarding = {
        name  = "net.ipv6.conf.all.forwarding"
        value = "0"
        file  = "/etc/sysctl.d/99-${local.host.name}-net-ipv6-conf-all-forwarding.conf"
      }
    }
  })
}

output "guests" {
  value = local.derived
}

output "lxc" {
  value = local.lxc
}

output "qemu" {
  value = local.qemu
}

output "sriov_vfs" {
  value = { for guest in local.derived : guest.vf => { mac = guest.mac, driver = guest.vf_driver, ifname = guest.vf_link } }
}

output "lxc_links" {
  value = {
    vmids = values(local.lxc)[*].vmid
    links = values(local.lxc)[*].vf_link
  }
}

output "guest_routes" {
  value = sort([for guest in local.derived : "${guest.address}/128"])
}
