# VP6670 assigns network interfaces and addresses to each Proxmox guest.

resource "linux_sysctl" "guest_pf_ipv6" {
  name  = "net.ipv6.conf.${local.host.guest_pf}.disable_ipv6"
  value = "1"
  file  = "/etc/sysctl.d/99-proxmox-guest-pf.conf"
}

resource "linux_sysctl" "forwarding" {
  for_each = toset(["net.ipv4.ip_forward", "net.ipv6.conf.all.forwarding"])
  name     = each.key
  value    = "0"
  file     = "/etc/sysctl.d/99-proxmox-${replace(each.key, ".", "-")}.conf"
}

resource "pveguest_host_network_interface" "guest_pf" {
  node       = local.host.node.key
  name       = local.host.guest_pf
  autostart  = true
  depends_on = [linux_sysctl.guest_pf_ipv6]
}

resource "proxmox_network_applier" "guest_pf" {
  node_name  = local.host.node.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.guest_pf.change_id }
}

resource "pveguest_host_sriov" "guests" {
  node   = local.host.node.key
  ifname = local.host.guest_pf
  numvfs = 16
  vfs = { for guest in local.host.guest_networks : tostring(guest.index) => {
    mac    = guest.mac
    driver = guest.driver
    ifname = guest.ifname
  } }
  depends_on = [proxmox_network_applier.guest_pf, module.overlay]
}

resource "linux_sysctl" "guest_pf_secondary_ipv6" {
  name  = "net.ipv6.conf.${local.host.guest_pf_secondary}.disable_ipv6"
  value = "1"
  file  = "/etc/sysctl.d/99-proxmox-guest-pf-secondary.conf"
}

resource "pveguest_host_network_interface" "guest_pf_secondary" {
  node       = local.host.node.key
  name       = local.host.guest_pf_secondary
  autostart  = true
  depends_on = [linux_sysctl.guest_pf_secondary_ipv6]
}

resource "proxmox_network_applier" "guest_pf_secondary" {
  node_name  = local.host.node.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.guest_pf_secondary.change_id }
}

resource "pveguest_host_sriov" "guests_secondary" {
  node   = local.host.node.key
  ifname = local.host.guest_pf_secondary
  numvfs = 16
  vfs = { for guest in local.host.guest_networks : tostring(guest.index) => {
    mac    = guest.secondary_mac
    driver = guest.driver
    ifname = guest.secondary_ifname
  } if try(guest.secondary_mac, null) != null }
  depends_on = [proxmox_network_applier.guest_pf_secondary, module.overlay]
}

resource "pveguest_host_kernel_modules" "host" {
  node       = local.host.node.key
  modules    = ["bonding"]
  depends_on = [module.overlay]
}

resource "pveguest_host_network_interface" "management" {
  node      = local.host.node.key
  name      = "enp4s0"
  autostart = true
  cidr      = var.management_ipv4_cidr
  cidr6     = var.management_ipv6_cidr
  gateway   = var.management_ipv4_gateway
}

resource "proxmox_network_applier" "management" {
  node_name  = local.host.node.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.management.change_id }
}
