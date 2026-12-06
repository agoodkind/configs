module "unattended_upgrades" {
  source = "../modules/unattended-upgrades"

  mail_to = "root"
}

module "mail" {
  source = "../modules/mail"

  release_tag     = "202611160557-1d-9875b96"
  sha256          = "ed240a4dd5baae5cb493861d294a4eed18e973d86615c00d3c279a15440203b4"
  local_recipient = "alex@goodkind.io"
}

module "smtp2go" {
  source = "../modules/smtp2go"

  api_key = data.onepassword_item.smtp2go_api_key.password
}
