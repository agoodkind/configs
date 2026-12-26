module "unattended_upgrades" {
  source = "../modules/unattended-upgrades"

  mail_to = "root"

  depends_on = [module.mail, module.smtp2go]
}

module "mail" {
  source = "../modules/mail"

  local_recipient = "alex@goodkind.io"
}

module "smtp2go" {
  source = "../modules/smtp2go"

  api_key = data.onepassword_item.smtp2go_api_key.password
}
