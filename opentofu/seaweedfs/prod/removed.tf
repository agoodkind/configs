# This file drops legacy seaweedfs/prod resources from OpenTofu state without destroying live SeaweedFS services on vp6670.

removed {
  from = module.seaweedfs

  lifecycle {
    destroy = false
  }
}
