# This file defines a weekly reboot window that r640 uses to finish installed updates on a separate night from other hosts.

locals {
  reboot_schedule = "Thu *-*-* 03:00:00"
}
