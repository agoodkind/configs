# This file drops legacy remote_file state entries that p8z68 replaces with linux_file without deleting live overlay files.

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
