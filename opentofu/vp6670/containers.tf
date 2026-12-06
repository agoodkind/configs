resource "proxmox_virtual_environment_container" "guest" {
  for_each      = module.vp6670.containers
  node_name     = module.vp6670.host.name
  vm_id         = each.value.vmid
  tags          = [each.value.kind, each.value.role]
  started       = true
  start_on_boot = true
  unprivileged  = true

  initialization {
    hostname = each.value.name
    dns {
      domain = "vmnet.${module.vp6670.host.site}.goodkind.io"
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

  depends_on = [pveguest_host_sriov.guests]

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [initialization[0].user_account, operating_system[0].template_file_id]
  }
}

resource "pveguest_container_options" "hostnic" {
  for_each   = module.vp6670.containers
  node       = module.vp6670.host.name
  vmid       = each.value.vmid
  options    = { hostnic0 = "link=${each.value.ifname},name=eth0" }
  depends_on = [proxmox_virtual_environment_container.guest]
}

resource "pveguest_apt_packages" "network" {
  for_each       = module.vp6670.containers
  node           = module.vp6670.host.name
  vmid           = each.value.vmid
  kind           = each.value.kind
  packages       = ["perl", "iproute2", "systemd", "ifupdown", "procps", "isc-dhcp-client", "resolvconf"]
  start_services = false
  depends_on     = [pveguest_container_options.hostnic]
}

resource "pveguest_network_interface" "eth0" {
  for_each    = module.vp6670.containers
  node        = module.vp6670.host.name
  vmid        = each.value.vmid
  kind        = each.value.kind
  backend     = "ifupdown"
  name        = "eth0"
  mac         = each.value.mac
  phase       = "active"
  dhcp4       = true
  slaac       = true
  addresses   = ["${each.value.address}/${module.vp6670.host.guest_prefix_length}"]
  dns_servers = module.vp6670.host.dns_servers
  depends_on  = [pveguest_apt_packages.network]
}
