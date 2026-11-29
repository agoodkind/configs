locals {
  send_email_release_tag = "202611290342-21-f4b65fc"
  send_email_sha256      = "645adc73d605d797e257647d0a5641836a45ecc17c8a141f2bfc5c6ea3bffdcc"
}

provider "linux" {
  ssh = {
    host     = local.service_mapping.suburban_hypervisor.ipv6
    host_key = local.service_mapping.suburban_hypervisor.ssh_host_key
  }
}

module "unattended_upgrades" {
  source = "../../modules/unattended-upgrades"

  mail_to = "root"

  depends_on = [module.mail, module.smtp2go]
}

module "mail" {
  source = "../../modules/mail"

  release_tag     = local.send_email_release_tag
  sha256          = local.send_email_sha256
  local_recipient = "alex@goodkind.io"
}

module "smtp2go" {
  source = "../../modules/smtp2go"

  api_key = var.vault_smtp2go_api_key
}
