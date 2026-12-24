# This file defines a weekly reboot window that vp6670 uses to finish installed updates on a separate night from other hosts.

locals {
  reboot_schedule = "Wed *-*-* 03:00:00"
}
