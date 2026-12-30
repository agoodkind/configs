# This file defines host identity, Ethernet, and DNS settings that r640 uses for management access.

locals {
  automation_user            = "opentofu@pve"
  automation_token_principal = "opentofu@pve!host"
  acme_account               = "default"
  acme_plugin                = "cf"
  grub_cmdline_linux_default = "systemd.show_status=1"
  hosts_file_path            = "/etc/hosts"
  otel_host_site             = "collingwood"
}

resource "linux_sysctl" "host" {
  for_each = local.host.sysctls
  name     = each.value.name
  value    = each.value.value
  file     = each.value.file
}

resource "linux_file_line" "hosts" {
  for_each          = local.host.hosts_entries
  path              = local.hosts_file_path
  line              = each.value.line
  match             = each.value.match
  remove_on_destroy = false
}

resource "linux_hostname" "host" {
  name       = local.host.name
  depends_on = [linux_file_line.hosts]
}

resource "pveguest_host_network_interface" "management" {
  node      = local.host.name
  name      = local.host.management_interface
  autostart = true
  cidr      = local.host.management_ipv4_cidr
  cidr6     = local.host.management_ipv6_cidr
  gateway   = local.host.management_ipv4_gateway

  depends_on = [module.network_access]
}

resource "proxmox_virtual_environment_dns" "host" {
  node_name = local.host.name
  domain    = local.host.management_domain
  servers   = local.host.dns_servers

  depends_on = [module.network_access]
}
