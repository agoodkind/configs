# This file installs and runs Tayga stateless NAT64 service that p8z68 uses to translate 64:ff9b::/96 traffic for IPv6-only guests.

locals {
  tayga_package_name   = "tayga"
  tayga_conf_path      = "/etc/tayga.conf"
  tayga_service_path   = "/etc/systemd/system/tayga.service"
  tayga_unit_name      = "tayga.service"
  tayga_file_mode      = "0644"
  tayga_file_owner     = "root"
  tayga_ipv4_addr_host = 1
  tayga_ipv4_peer_host = 2
}

resource "linux_package" "tayga" {
  name = local.tayga_package_name
}

resource "linux_file" "tayga_conf" {
  path    = local.tayga_conf_path
  content = templatefile("${path.module}/files/tayga.conf.tftpl", local.tayga_template_vars)
  mode    = local.tayga_file_mode
  owner   = local.tayga_file_owner
  group   = local.tayga_file_owner

  depends_on = [linux_package.tayga]
}

resource "linux_file" "tayga_service" {
  path    = local.tayga_service_path
  content = templatefile("${path.module}/files/tayga.service.tftpl", local.tayga_template_vars)
  mode    = local.tayga_file_mode
  owner   = local.tayga_file_owner
  group   = local.tayga_file_owner

  depends_on = [linux_package.tayga]
}

resource "linux_systemd_unit" "tayga" {
  name              = local.tayga_unit_name
  daemon_reload     = true
  enabled           = true
  active            = true
  revert_on_destroy = true
  triggers = {
    conf    = linux_file.tayga_conf.sha256
    service = linux_file.tayga_service.sha256
  }

  depends_on = [
    linux_package.tayga,
    linux_file.tayga_conf,
    linux_file.tayga_service,
    linux_systemd_unit.nftables,
    proxmox_sdn_applier.suburban,
  ]
}
