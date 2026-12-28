# This file derives rendered file contents and trigger strings that proxmox/sso-host passes to Linux file and systemd resources.

locals {
  apt_keyring_content    = file(format(local.path_join_format, path.module, local.apt_keyring_file))
  apt_source_content     = file(format(local.path_join_format, path.module, local.apt_source_file))
  service_content        = file(format(local.path_join_format, path.module, local.service_file))
  sshd_dropin_content    = file(format(local.path_join_format, path.module, local.sshd_dropin_file))
  ssh_ca_content         = format(local.line_format, trimspace(var.ssh_ca_public_key))
  token_version_trigger  = tostring(var.tunnel_token_version)
  extra_ssh_port_set     = toset([for port in compact([var.extra_ssh_port]) : tostring(port)])
  extra_ssh_port_trigger = join(local.path_join_format, [for file in values(linux_file.sshd_extra_port) : file.sha256])
  sshd_extra_port_content = one([
    for port in compact([var.extra_ssh_port]) :
    format(local.sshd_extra_port_format, tonumber(port))
  ])
}
