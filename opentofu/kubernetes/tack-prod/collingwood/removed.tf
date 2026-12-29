# This file drops retired container 118 tidb-backup-watch pveguest resources from kubernetes/tack-prod/collingwood state while removing pveguest.storage provider configuration ahead of container 118 deletion.

removed {
  from = pveguest_file.monitor_header

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_file.monitor

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_systemd_unit.monitor

  lifecycle {
    destroy = false
  }
}
