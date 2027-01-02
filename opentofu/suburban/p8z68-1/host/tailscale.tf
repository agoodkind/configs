# This file installs Tailscale APT repository configuration, package, and tailscaled service that p8z68 uses for site-to-site subnet routing.

locals {
  tailscale_path_join_format = "%s/%s"
  tailscale_apt_keyring_path = "/usr/share/keyrings/tailscale-archive-keyring.asc"
  tailscale_apt_keyring_file = "files/tailscale-archive-keyring.asc"
  tailscale_apt_source_path  = "/etc/apt/sources.list.d/tailscale.sources"
  tailscale_apt_source_file  = "files/tailscale.sources"
  tailscale_package_name     = "tailscale"
  tailscale_unit_name        = "tailscaled.service"
  tailscale_file_mode        = "0644"
  tailscale_file_owner       = "root"
}

resource "linux_file" "tailscale_apt_keyring" {
  path    = local.tailscale_apt_keyring_path
  content = local.tailscale_apt_keyring_content
  mode    = local.tailscale_file_mode
  owner   = local.tailscale_file_owner
  group   = local.tailscale_file_owner
}

resource "linux_file" "tailscale_apt_source" {
  path    = local.tailscale_apt_source_path
  content = local.tailscale_apt_source_content
  mode    = local.tailscale_file_mode
  owner   = local.tailscale_file_owner
  group   = local.tailscale_file_owner
}

resource "linux_package" "tailscale" {
  name = local.tailscale_package_name

  depends_on = [
    linux_file.tailscale_apt_keyring,
    linux_file.tailscale_apt_source,
  ]
}

resource "linux_systemd_unit" "tailscaled" {
  name              = local.tailscale_unit_name
  daemon_reload     = true
  enabled           = true
  active            = true
  revert_on_destroy = true

  depends_on = [
    linux_package.tailscale,
    linux_systemd_unit.nftables,
    proxmox_sdn_applier.suburban,
  ]
}
