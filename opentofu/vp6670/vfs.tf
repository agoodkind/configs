resource "linux_sysctl" "guest_port_ipv6" {
  name  = "net.ipv6.conf.${local.vp6670.host.guest_port}.disable_ipv6"
  value = "1"
  file  = "/etc/sysctl.d/99-vp6670-guest-port.conf"
}

resource "linux_sysctl" "forwarding" {
  for_each = toset(["net.ipv4.ip_forward", "net.ipv6.conf.all.forwarding"])
  name     = each.key
  value    = "0"
  file     = "/etc/sysctl.d/99-vp6670-${replace(each.key, ".", "-")}.conf"
}

resource "pveguest_host_network_interface" "guest_port" {
  node       = local.vp6670.host.name
  name       = local.vp6670.host.guest_port
  autostart  = true
  depends_on = [linux_sysctl.guest_port_ipv6]
}

resource "proxmox_network_applier" "guest_port" {
  node_name  = local.vp6670.host.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.guest_port.change_id }
}

resource "pveguest_host_sriov" "guests" {
  node   = local.vp6670.host.name
  ifname = local.vp6670.host.guest_port
  numvfs = local.vp6670.host.guest_port_vfs
  vfs = { for guest in local.guests : tostring(guest.vf) => {
    mac    = guest.mac
    driver = guest.kind == "lxc" ? "iavf" : "vfio-pci"
    ifname = guest.kind == "lxc" ? guest.ifname : null
  } }
  depends_on = [proxmox_network_applier.guest_port, module.overlay]
}
