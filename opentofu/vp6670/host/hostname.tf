locals {
  # Each pattern selects the existing line for one address family that ends
  # with the short host name.
  host_entries = {
    ipv4 = {
      address = split("/", var.management_ipv4_cidr)[0]
      match   = "^[0-9.]+[[:space:]].*[[:space:]]${local.host.identity.hostname}$"
    }
    ipv6 = {
      address = split("/", var.management_ipv6_cidr)[0]
      match   = "^[0-9a-f:]+[[:space:]].*[[:space:]]${local.host.identity.hostname}$"
    }
  }
  hosts_record_address     = "[[:xdigit:].:]*[.:][[:xdigit:].:]*"
  legacy_host_names        = "(vault|hypervisor\\.vault\\.${replace(module.contracts.management_domain, ".", "\\.")})"
  remove_legacy_host_alias = "s/^([[:blank:]]*${local.hosts_record_address}([[:blank:]]+[^#[:blank:]]+)*)[[:blank:]]+${local.legacy_host_names}([[:blank:]#]|$)/\\1\\4/"
}

resource "linux_file_line" "hosts" {
  for_each          = local.host_entries
  path              = "/etc/hosts"
  line              = "${each.value.address} ${local.host.identity.fqdn} ${local.host.identity.hostname}"
  match             = each.value.match
  remove_on_destroy = false
}

# Remove any old aliases that remain after writing both new host entries.
resource "linux_sed" "legacy_host_entries" {
  path     = "/etc/hosts"
  extended = true
  expressions = [
    local.remove_legacy_host_alias,
    "t removed_alias",
    "b",
    ": removed_alias",
    local.remove_legacy_host_alias,
    "t removed_alias",
    "s/^([[:blank:]]*)${local.hosts_record_address}[[:blank:]]*(#.*)$/\\1\\2/",
    "/^[[:blank:]]*${local.hosts_record_address}[[:blank:]]*$/d",
  ]
  depends_on = [linux_file_line.hosts]
}

resource "linux_hostname" "host" {
  name       = local.host.identity.hostname
  depends_on = [linux_sed.legacy_host_entries]
}
