# This file defines literal guest base configuration settings that vp6670 passes to shared base modules.

locals {
  guest_public_keys         = []
  guest_authorized_keys     = []
  guest_restricted_keys     = []
  guest_timezone            = "America/Los_Angeles"
  guest_password_version    = 1
  guest_updater_run         = true
  guest_updater_delay       = 300
  guest_wait_online_default = null
  guest_wait_online_by_kind = {
    lxc = false
  }
}
