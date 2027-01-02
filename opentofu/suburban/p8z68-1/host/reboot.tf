# This file defines a weekly reboot window that p8z68 uses to finish installed updates on a separate night from other hosts.

locals {
  reboot_schedule = "Mon *-*-* 03:00:00"
}
