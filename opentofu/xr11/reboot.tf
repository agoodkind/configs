# This file defines a weekly reboot window that xr11 uses to finish installed updates on a separate night from other hosts.

locals {
  reboot_schedule = "Sun *-*-* 03:00:00"
}
