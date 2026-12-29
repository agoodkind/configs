# This file defines an empty pveguest.storage resource while kubernetes/tack-prod/collingwood destroys retired container 118 tidb-backup-watch resources before removing pveguest.storage.

locals {
  retired_monitor_files = tomap({})
}

resource "pveguest_file" "monitor" {
  provider = pveguest.storage
  for_each = local.retired_monitor_files

  node    = each.value.node
  vmid    = each.value.vmid
  kind    = each.value.kind
  path    = each.value.path
  content = each.value.content
  mode    = each.value.mode
}
