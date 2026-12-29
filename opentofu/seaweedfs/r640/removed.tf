# This file drops legacy seaweedfs/r640 resources from OpenTofu state without destroying live SeaweedFS services on r640.

removed {
  from = module.seaweedfs

  lifecycle {
    destroy = false
  }
}
