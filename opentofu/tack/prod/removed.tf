# This file defines one-time state detachments that tack/prod uses to release transferred module.k3s resources and keep tack-app.yaml on disk until K3s deploy markers are stripped.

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
