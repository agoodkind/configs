# This file defines APT repository, cloudflared connector service, and sshd TrustedUserCAKeys resources that proxmox/sso-host manages on Proxmox hypervisors.

locals {
  apt_keyring_path        = "/usr/share/keyrings/cloudflare-archive-keyring.asc"
  apt_keyring_file        = "files/cloudflare-archive-keyring.asc"
  apt_source_path         = "/etc/apt/sources.list.d/cloudflare-cloudflared.sources"
  apt_source_file         = "files/cloudflare-cloudflared.sources"
  cloudflared_pkg         = "cloudflared"
  token_path              = "/etc/cloudflared/token"
  service_path            = "/etc/systemd/system/cloudflared-host.service"
  service_file            = "files/cloudflared-host.service"
  service_name            = "cloudflared-host.service"
  ssh_ca_path             = "/etc/ssh/ca.pub"
  sshd_dropin_path        = "/etc/ssh/sshd_config.d/90-cloudflare-ca.conf"
  sshd_dropin_file        = "files/90-cloudflare-ca.conf"
  sshd_extra_port_path    = "/etc/ssh/sshd_config.d/91-automation-port.conf"
  sshd_extra_port_format  = "# This drop-in opens an additional SSH port for direct automation traffic.\nPort 22\nPort %d\n"
  sshd_service_name       = "ssh.service"
  public_file_mode        = "0644"
  secret_file_mode        = "0600"
  root_owner              = "root"
  path_join_format        = "%s/%s"
  line_format             = "%s\n"
  daemon_reload_enabled   = true
  service_enabled         = true
  service_active          = true
  revert_service_on_clean = true
}

resource "linux_file" "cloudflare_apt_keyring" {
  provider = goodkind-linux

  path    = local.apt_keyring_path
  content = local.apt_keyring_content
  mode    = local.public_file_mode
  owner   = local.root_owner
  group   = local.root_owner
}

resource "linux_file" "cloudflare_apt_source" {
  provider = goodkind-linux

  path    = local.apt_source_path
  content = local.apt_source_content
  mode    = local.public_file_mode
  owner   = local.root_owner
  group   = local.root_owner
}

resource "linux_package" "cloudflared" {
  provider = goodkind-linux

  name = local.cloudflared_pkg

  depends_on = [
    linux_file.cloudflare_apt_keyring,
    linux_file.cloudflare_apt_source,
  ]
}

resource "linux_file" "cloudflared_token" {
  provider = goodkind-linux

  path               = local.token_path
  mode               = local.secret_file_mode
  content_wo         = var.tunnel_token
  content_wo_version = var.tunnel_token_version

  depends_on = [linux_package.cloudflared]
}

resource "linux_file" "cloudflared_service" {
  provider = goodkind-linux

  path    = local.service_path
  content = local.service_content
  mode    = local.public_file_mode
  owner   = local.root_owner
  group   = local.root_owner
}

resource "linux_systemd_unit" "cloudflared_host" {
  provider = goodkind-linux

  name              = local.service_name
  daemon_reload     = local.daemon_reload_enabled
  enabled           = local.service_enabled
  active            = local.service_active
  revert_on_destroy = local.revert_service_on_clean
  triggers = {
    service       = linux_file.cloudflared_service.sha256
    token_version = local.token_version_trigger
  }

  depends_on = [
    linux_package.cloudflared,
    linux_file.cloudflared_token,
    linux_file.cloudflared_service,
  ]
}

resource "linux_file" "ssh_ca_pub" {
  provider = goodkind-linux

  path    = local.ssh_ca_path
  content = local.ssh_ca_content
  mode    = local.public_file_mode
  owner   = local.root_owner
  group   = local.root_owner
}

resource "linux_file" "sshd_cloudflare_ca" {
  provider = goodkind-linux

  path    = local.sshd_dropin_path
  content = local.sshd_dropin_content
  mode    = local.public_file_mode
  owner   = local.root_owner
  group   = local.root_owner
}

resource "linux_file" "sshd_extra_port" {
  provider = goodkind-linux
  for_each = local.extra_ssh_port_set

  path    = local.sshd_extra_port_path
  content = local.sshd_extra_port_content
  mode    = local.public_file_mode
  owner   = local.root_owner
  group   = local.root_owner
}

resource "linux_systemd_unit" "sshd" {
  provider = goodkind-linux

  name    = local.sshd_service_name
  enabled = local.service_enabled
  active  = local.service_active
  triggers = {
    ca         = linux_file.ssh_ca_pub.sha256
    conf       = linux_file.sshd_cloudflare_ca.sha256
    extra_port = local.extra_ssh_port_trigger
  }

  depends_on = [
    linux_file.ssh_ca_pub,
    linux_file.sshd_cloudflare_ca,
    linux_file.sshd_extra_port,
  ]
}
