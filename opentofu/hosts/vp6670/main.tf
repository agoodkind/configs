locals {
  facts = yamldecode(file("${path.module}/hosts.yaml"))
  host = merge(local.facts.host, {
    management_fqdn = "pve.${local.facts.host.name}.management.${local.facts.host.site}.goodkind.io"
  })

  declared_containers = {
    for role, container in local.facts.containers : container.name => merge(container, {
      role = role
      kind = "lxc"
    })
  }
  declared_vms = merge([
    for role, pool in local.facts.vm_pools : {
      for index in range(pool.size) : "${pool.name}-${index + 1}" => {
        role       = role
        kind       = "qemu"
        name       = "${pool.name}-${index + 1}"
        vmid       = pool.first_vmid + index
        vf         = pool.first_vf + index
        cores      = pool.cores
        memory_mib = pool.memory_mib
        disk_gib   = pool.disk_gib
      }
    }
  ]...)

  guests = {
    for name, guest in merge(local.declared_containers, local.declared_vms) : name => merge(guest, {
      node     = local.host.name
      address  = "${local.host.guest_prefix}${guest.vmid}"
      hostname = "${name}.vmnet.${local.host.site}.goodkind.io"
      mac      = "bc:24:11:00:${substr(format("%04d", guest.vmid), 0, 2)}:${substr(format("%04d", guest.vmid), 2, 2)}"
      ifname   = "vfct${guest.vmid}"
    })
  }
  containers = { for role, container in local.facts.containers : role => local.guests[container.name] }
  vms        = { for name, vm in local.declared_vms : name => local.guests[name] }
}

output "host" {
  value = local.host
}

output "guests" {
  value = local.guests
}

output "containers" {
  value = local.containers
}

output "vms" {
  value = local.vms
}

output "vm_pools" {
  value = {
    for role, pool in local.facts.vm_pools : role => {
      name      = pool.name
      size      = pool.size
      hostname  = "${pool.name}.vmnet.${local.host.site}.goodkind.io"
      nodes     = { for name, vm in local.vms : name => vm if vm.role == role }
      addresses = [for vm in local.vms : vm.address if vm.role == role]
    }
  }
}

output "pool_records" {
  value = {
    for name, vm in local.vms : name => {
      hostname = "${local.facts.vm_pools[vm.role].name}.vmnet.${local.host.site}.goodkind.io"
      address  = vm.address
    }
  }
}

output "sriov_vfs" {
  value = {
    for guest in local.guests : tostring(guest.vf) => {
      mac    = guest.mac
      driver = guest.kind == "lxc" ? "iavf" : "vfio-pci"
      ifname = guest.kind == "lxc" ? guest.ifname : null
    }
  }
}

output "container_links" {
  value = {
    vmids = [for container in local.containers : container.vmid]
    links = [for container in local.containers : container.ifname]
  }
}
