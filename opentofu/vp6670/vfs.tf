# This file defines kernel parameters, physical network port settings, and virtual function assignments that vp6670 uses for guest networking.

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
  depends_on = [linux_sysctl.host, module.network_access]
}

resource "pveguest_host_sriov" "guests" {
  provider   = pveguest.sriov
  node       = pveguest_host_network_interface.guest_port.node
  ifname     = pveguest_host_network_interface.guest_port.name
  numvfs     = local.host.guest_port_vfs
  depends_on = [module.overlay_sriov]
}

resource "pveguest_host_sriov_vf" "guest" {
  provider  = pveguest.sriov
  for_each  = local.inventory.guests
  node      = pveguest_host_sriov.guests.node
  ifname    = pveguest_host_sriov.guests.ifname
  vf        = each.value.vf
  mac       = each.value.mac
  driver    = each.value.vf_driver
  vf_ifname = each.value.vf_link
}
