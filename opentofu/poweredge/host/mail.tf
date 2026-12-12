provider "linux" {
  ssh = {
    host        = local.host.ipv6
    host_key    = local.host.ssh_host_key
    agent       = false
    private_key = ephemeral.onepassword_item.deployment_ssh_key.private_key_openssh
  }
}

resource "linux_file_line" "hosts" {
  path              = "/etc/hosts"
  line              = "${local.host.ipv4} ${local.host.hostname} ${split(".", local.host.hostname)[0]}"
  match             = "^${replace(local.host.ipv4, ".", "\\.")}[[:space:]]"
  remove_on_destroy = false
}

module "unattended_upgrades" {
  source = "../../modules/unattended-upgrades"

  mail_to = "root"
}

module "mail" {
  source = "../../modules/mail"

  release_tag     = local.send_email_release_tag
  sha256          = local.send_email_sha256
  local_recipient = "alex@goodkind.io"

  depends_on = [linux_file_line.hosts]
}

module "smtp2go" {
  source = "../../modules/smtp2go"

  api_key = data.onepassword_item.smtp2go_api_key.password
}
