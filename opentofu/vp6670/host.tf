resource "pveguest_host_network_interface" "management" {
  node      = module.vp6670.host.name
  name      = module.vp6670.host.management_interface
  autostart = true
  cidr      = module.vp6670.host.management_ipv4_cidr
  cidr6     = module.vp6670.host.management_ipv6_cidr
  gateway   = module.vp6670.host.management_ipv4_gateway
}

resource "proxmox_network_applier" "management" {
  node_name  = module.vp6670.host.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.management.change_id }
}

resource "linux_file_line" "hosts" {
  for_each          = module.vp6670.host.hosts_entries
  path              = "/etc/hosts"
  line              = each.value.line
  match             = each.value.match
  remove_on_destroy = false
}

resource "linux_hostname" "vp6670" {
  name       = module.vp6670.host.name
  depends_on = [linux_file_line.hosts]
}

resource "proxmox_virtual_environment_dns" "vp6670" {
  node_name = module.vp6670.host.name
  domain    = module.vp6670.host.management_domain
  servers   = module.vp6670.host.dns_servers
}
