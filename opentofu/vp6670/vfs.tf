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
  depends_on = [proxmox_network_applier.guest_port, module.overlay, module.overlay_sriov]
}

resource "pveguest_host_sriov_vf" "guest" {
  for_each  = local.inventory.guests
  node      = pveguest_host_sriov.guests.node
  ifname    = pveguest_host_sriov.guests.ifname
  vf        = each.value.vf
  mac       = each.value.mac
  driver    = each.value.vf_driver
  vf_ifname = each.value.vf_link
}

resource "pveguest_host_sriov_vf" "retired_terrakube" {
  node   = pveguest_host_sriov.guests.node
  ifname = pveguest_host_sriov.guests.ifname
  vf     = local.retired_terrakube_vf
  mac    = local.retired_terrakube_mac
  driver = local.retired_vf_driver
}
