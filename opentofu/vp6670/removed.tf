# This file drops legacy remote_file state entries that vp6670 replaces with linux_file without deleting live overlay files.

removed {
  from = module.overlay.remote_file.templates

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.overlay.remote_file.script

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.overlay.remote_file.patches

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.network_access.remote_file.network

  lifecycle {
    destroy = false
  }
}
