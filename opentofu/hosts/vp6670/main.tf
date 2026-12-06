locals {
  facts = yamldecode(file("${path.module}/hosts.yaml"))
  host = merge(local.facts.host, {
    management_fqdn = "pve.${local.facts.host.name}.management.${local.facts.host.site}.goodkind.io"
  })
  groups = {
    for group, guests in local.facts.groups : group => {
      for name, guest in guests : name => merge(guest, {
        group    = group
        node     = local.host.name
        address  = "${local.host.guest_prefix}${guest.vmid}"
        hostname = "${name}.vmnet.${local.host.site}.goodkind.io"
        mac      = "bc:24:11:00:${substr(format("%04d", guest.vmid), 0, 2)}:${substr(format("%04d", guest.vmid), 2, 2)}"
        ifname   = "vfct${guest.vmid}"
      })
    }
  }
}

output "host" {
  value = local.host
}

output "groups" {
  value = local.groups
}

output "guests" {
  value = merge(values(local.groups)...)
}
