# This file defines operating system settings that XR11 uses for host identification and routing.

locals {
  grub_cmdline_linux_default = "systemd.show_status=1"
  hosts_file_path            = "/etc/hosts"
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
