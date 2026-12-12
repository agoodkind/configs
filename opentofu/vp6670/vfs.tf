resource "linux_sysctl" "host" {
  for_each = local.host.sysctls
  name     = each.value.name
  value    = each.value.value
  file     = each.value.file
}

resource "pveguest_host_network_interface" "guest_port" {
  node       = local.host.name
  name       = local.host.guest_port
  autostart  = true
  depends_on = [linux_sysctl.host]
}

resource "proxmox_network_applier" "guest_port" {
  node_name  = local.host.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.guest_port.change_id }
}

resource "pveguest_host_sriov" "guests" {
  node       = local.host.name
  ifname     = local.host.guest_port
  numvfs     = local.host.guest_port_vfs
  vfs        = local.inventory.sriov_vfs
  depends_on = [proxmox_network_applier.guest_port, module.overlay, module.overlay_sriov]
}
