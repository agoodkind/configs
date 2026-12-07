resource "pveguest_host_network_interface" "management" {
  node      = local.host.name
  name      = local.host.management_interface
  autostart = true
  cidr      = local.host.management_ipv4_cidr
  cidr6     = local.host.management_ipv6_cidr
  gateway   = local.host.management_ipv4_gateway
}

resource "proxmox_network_applier" "management" {
  node_name  = local.host.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.management.change_id }
}

resource "linux_file_line" "hosts" {
  for_each          = local.host.hosts_entries
  path              = "/etc/hosts"
  line              = each.value.line
  match             = each.value.match
  remove_on_destroy = false
}

resource "linux_hostname" "host" {
  name       = local.host.name
  depends_on = [linux_file_line.hosts]
}

resource "proxmox_virtual_environment_dns" "host" {
  node_name = local.host.name
  domain    = local.host.management_domain
  servers   = local.host.dns_servers
}
