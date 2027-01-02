# Guest setup uses these defaults for system services on four workload VMs.

locals {
  guest_public_keys         = []
  guest_authorized_keys     = []
  guest_restricted_keys     = []
  guest_timezone            = "America/Los_Angeles"
  mail_local_recipient      = "alex@goodkind.io"
  guest_updater_run         = true
  guest_updater_delay       = 300
  guest_wait_online_default = null
}
