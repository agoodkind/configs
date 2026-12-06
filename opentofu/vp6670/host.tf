resource "pveguest_host_network_interface" "management" {
  node      = local.vp6670.host.name
  name      = local.vp6670.host.management_interface
  autostart = true
  cidr      = "${local.vp6670.host.management_ipv4}/${local.vp6670.host.management_ipv4_prefix}"
  cidr6     = "${local.vp6670.host.management_ipv6}/${local.vp6670.host.management_ipv6_prefix}"
  gateway   = local.vp6670.host.management_ipv4_gateway
}

resource "proxmox_network_applier" "management" {
  node_name  = local.vp6670.host.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.management.change_id }
}

resource "linux_file_line" "hosts" {
  for_each = {
    ipv4 = { address = local.vp6670.host.management_ipv4, match = "^[0-9.]+[[:space:]].*[[:space:]]${local.vp6670.host.name}$" }
    ipv6 = { address = local.vp6670.host.management_ipv6, match = "^[0-9a-f:]+[[:space:]].*[[:space:]]${local.vp6670.host.name}$" }
  }
  path              = "/etc/hosts"
  line              = "${each.value.address} ${local.management_fqdn} ${local.vp6670.host.name}"
  match             = each.value.match
  remove_on_destroy = false
}

resource "linux_hostname" "vp6670" {
  name       = local.vp6670.host.name
  depends_on = [linux_file_line.hosts]
}

resource "proxmox_virtual_environment_dns" "vp6670" {
  node_name = local.vp6670.host.name
  domain    = "management.${local.vp6670.host.site}.goodkind.io"
  servers   = local.vp6670.host.dns_servers
}
