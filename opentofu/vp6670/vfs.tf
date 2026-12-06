resource "linux_sysctl" "host" {
  for_each = module.vp6670.host.sysctls
  name     = each.value.name
  value    = each.value.value
  file     = each.value.file
}

resource "pveguest_host_network_interface" "guest_port" {
  node       = module.vp6670.host.name
  name       = module.vp6670.host.guest_port
  autostart  = true
  depends_on = [linux_sysctl.host]
}

resource "proxmox_network_applier" "guest_port" {
  node_name  = module.vp6670.host.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.guest_port.change_id }
}

resource "pveguest_host_sriov" "guests" {
  node       = module.vp6670.host.name
  ifname     = module.vp6670.host.guest_port
  numvfs     = module.vp6670.host.guest_port_vfs
  vfs        = module.vp6670.sriov_vfs
  depends_on = [proxmox_network_applier.guest_port, module.overlay]
}
