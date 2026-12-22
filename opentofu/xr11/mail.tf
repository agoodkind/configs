# This file defines unattended upgrade and mail relay settings that xr11 passes to shared host modules.

locals {
  unattended_upgrades_mail_to = "root"
  send_email_release_tag      = "202611160557-1d-9875b96"
  send_email_sha256           = "ed240a4dd5baae5cb493861d294a4eed18e973d86615c00d3c279a15440203b4"
  mail_local_recipient        = "alex@goodkind.io"
}
