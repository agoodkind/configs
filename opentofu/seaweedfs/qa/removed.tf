# This file drops legacy seaweedfs/qa resources from OpenTofu state without destroying live SeaweedFS services on p8z68.

removed {
  from = module.seaweedfs

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_file.state_directory

  lifecycle {
    destroy = false
  }
}
