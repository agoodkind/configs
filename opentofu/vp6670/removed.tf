# This file drops retired container 118 SMTP2GO user and hostnic option state from vp6670 without blocked API calls so OpenTofu can delete container 118.

removed {
  from = smtp2go_user.retired_seaweedfs

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_container_options.retired_seaweedfs_hostnic

  lifecycle {
    destroy = false
  }
}
