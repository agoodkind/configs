# This file defines unattended upgrade and mail relay settings that vp6670 passes to shared host modules.

locals {
  unattended_upgrades_mail_to = "root"
  mail_local_recipient        = "alex@goodkind.io"
}
