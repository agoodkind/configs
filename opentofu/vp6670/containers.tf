# This file defines unprivileged containers and network packages that vp6670 provisions for Collingwood guests.

resource "proxmox_virtual_environment_container" "guest" {
  for_each      = local.inventory.lxc
  node_name     = local.host.name
  vm_id         = each.value.vmid
  tags          = [each.value.kind]
  started       = true
  start_on_boot = true
  unprivileged  = true

  initialization {
    hostname = each.value.name
    dns {
      domain = local.host.guest_domain
    }
  }

  features {
    nesting = true
  }

  cpu {
    cores = each.value.cores
  }

  memory {
    dedicated = each.value.memory_mib
  }

  disk {
    datastore_id  = "local-lvm"
    size          = each.value.disk_gib
    mount_options = ["discard"]
  }

  operating_system {
    template_file_id = "storage:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
    type             = "debian"
  }

  depends_on = [pveguest_host_sriov_vf.guest]

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [initialization[0].user_account, operating_system[0].template_file_id]
  }
}

resource "pveguest_container_options" "hostnic" {
  for_each   = local.inventory.lxc
  node       = local.host.name
  vmid       = each.value.vmid
  options    = { hostnic0 = each.value.hostnic }
  depends_on = [proxmox_virtual_environment_container.guest, module.overlay_hostnic]
}

resource "pveguest_apt_packages" "network" {
  for_each       = local.inventory.lxc
  node           = local.host.name
  vmid           = each.value.vmid
  kind           = each.value.kind
  packages       = ["perl", "iproute2", "systemd", "ifupdown", "procps", "isc-dhcp-client", "resolvconf"]
  start_services = false
  depends_on     = [pveguest_container_options.hostnic]
}

resource "pveguest_network_interface" "eth0" {
  for_each    = local.inventory.lxc
  node        = local.host.name
  vmid        = each.value.vmid
  kind        = each.value.kind
  backend     = "ifupdown"
  name        = local.host.lxc_interface
  mac         = each.value.mac
  phase       = "active"
  dhcp4       = true
  slaac       = true
  addresses   = [each.value.cidr]
  dns_servers = local.host.dns_servers
  depends_on  = [pveguest_apt_packages.network]
}
