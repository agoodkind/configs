locals {
  management_fqdn = "pve.${local.host.name}.management.${local.host.site}.goodkind.io"

  declared = merge(
    { for role, guest in local.lxc : role => merge(guest, { kind = "lxc" }) },
    { for role, guest in local.qemu : role => merge(guest, { kind = "qemu" }) },
  )
  derived = {
    for role, guest in local.declared : role => merge(guest, {
      role     = role
      node     = local.host.name
      address  = "${local.host.guest_prefix}${guest.vmid}"
      hostname = "${guest.name}.vmnet.${local.host.site}.goodkind.io"
      mac      = "bc:24:11:00:${substr(format("%04d", guest.vmid), 0, 2)}:${substr(format("%04d", guest.vmid), 2, 2)}"
      ifname   = "vfct${guest.vmid}"
    })
  }
}

output "host" {
  value = merge(local.host, { management_fqdn = local.management_fqdn })
}

output "lxc" {
  value = { for role, guest in local.lxc : role => local.derived[role] }
}

output "qemu" {
  value = { for role, guest in local.qemu : role => local.derived[role] }
}

output "guests" {
  value = { for guest in local.derived : guest.name => guest }
}

output "sriov_vfs" {
  value = {
    for guest in local.derived : tostring(guest.vf) => {
      mac    = guest.mac
      driver = guest.kind == "lxc" ? "iavf" : "vfio-pci"
      ifname = guest.kind == "lxc" ? guest.ifname : null
    }
  }
}

output "lxc_links" {
  value = {
    vmids = [for role, guest in local.lxc : guest.vmid]
    links = [for role, guest in local.lxc : local.derived[role].ifname]
  }
}
