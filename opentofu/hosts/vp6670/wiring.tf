locals {
  mac_prefix       = "bc:24:11:00"                       # Guest MAC prefix.
  vmid_digit_count = 4                                   # VMID digits in MAC.
  vf_link_prefix   = "vfct"                              # LXC VF link prefix.
  vf_drivers       = { lxc = "iavf", qemu = "vfio-pci" } # VF driver per kind.
}

locals {
  guest_domain      = "${local.host.guest_network}.${local.host.site}.${local.host.domain}"
  management_domain = "${local.host.management_network}.${local.host.site}.${local.host.domain}"

  vmid_digits = {
    for name, guest in local.guests : name => format("%0${local.vmid_digit_count}d", guest.vmid)
  }
  mac_suffixes = {
    for name, digits in local.vmid_digits : name => "${substr(digits, 0, 2)}:${substr(digits, 2, 2)}"
  }

  derived = {
    for name, guest in local.guests : name => merge(guest, {
      name      = name
      node      = local.host.name
      address   = "${local.host.guest_prefix}${guest.vmid}"
      hostname  = "${name}.${local.guest_domain}"
      mac       = "${local.mac_prefix}:${local.mac_suffixes[name]}"
      vf_driver = local.vf_drivers[guest.kind]
      vf_link   = guest.kind == "lxc" ? "${local.vf_link_prefix}${guest.vmid}" : null
    })
  }
  lxc  = { for name, guest in local.derived : name => guest if guest.kind == "lxc" }
  qemu = { for name, guest in local.derived : name => guest if guest.kind == "qemu" }
}

output "host" {
  value = merge(local.host, {
    guest_domain      = local.guest_domain
    management_domain = local.management_domain
    management_fqdn   = "pve.${local.host.name}.${local.management_domain}"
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
