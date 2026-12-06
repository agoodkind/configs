resource "pveguest_host_network_interface" "management" {
  node      = module.vp6670.host.name
  name      = module.vp6670.host.management_interface
  autostart = true
  cidr      = "${module.vp6670.host.management_ipv4}/${module.vp6670.host.management_ipv4_prefix}"
  cidr6     = "${module.vp6670.host.management_ipv6}/${module.vp6670.host.management_ipv6_prefix}"
  gateway   = module.vp6670.host.management_ipv4_gateway
}

resource "proxmox_network_applier" "management" {
  node_name  = module.vp6670.host.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.management.change_id }
}

resource "linux_file_line" "hosts" {
  for_each = {
    ipv4 = { address = module.vp6670.host.management_ipv4, match = "^[0-9.]+[[:space:]].*[[:space:]]${module.vp6670.host.name}$" }
    ipv6 = { address = module.vp6670.host.management_ipv6, match = "^[0-9a-f:]+[[:space:]].*[[:space:]]${module.vp6670.host.name}$" }
  }
  path              = "/etc/hosts"
  line              = "${each.value.address} ${module.vp6670.host.management_fqdn} ${module.vp6670.host.name}"
  match             = each.value.match
  remove_on_destroy = false
}

resource "linux_hostname" "vp6670" {
  name       = module.vp6670.host.name
  depends_on = [linux_file_line.hosts]
}

resource "proxmox_virtual_environment_dns" "vp6670" {
  node_name = module.vp6670.host.name
  domain    = "management.${module.vp6670.host.site}.goodkind.io"
  servers   = module.vp6670.host.dns_servers
}
