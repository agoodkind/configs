# This file schedules weekly TRIM on separate nights for SSD pools on p8z68.

locals {
  trim_schedules = {
    "zfs-trim-weekly@rpool.timer"    = "Tue *-*-* 01:15:00"
    "zfs-trim-weekly@slowpool.timer" = "Fri *-*-* 01:45:00"
  }
}

resource "linux_file" "trim_schedule" {
  for_each = local.trim_schedules

  path    = "/etc/systemd/system/${each.key}.d/schedule.conf"
  mode    = "0644"
  owner   = "root"
  group   = "root"
  content = templatefile("${path.module}/trim.conf.tftpl", { schedule = each.value })
}

resource "linux_systemd_unit" "weekly_trim" {
  for_each = linux_file.trim_schedule

  name              = each.key
  daemon_reload     = true
  enabled           = true
  active            = true
  revert_on_destroy = true
  triggers          = { schedule = each.value.sha256 }
}
