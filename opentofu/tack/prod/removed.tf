# This file detaches transferred K3s cluster resources and legacy application manifest file from tack/prod state without destroying live cluster resources.

removed {
  from = module.k3s

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.tack_application.pveguest_file.application_manifest

  lifecycle {
    destroy = false
  }
}
