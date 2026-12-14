# This file defines state moves that seaweedfs/prod uses to migrate existing SeaweedFS resources into module.seaweedfs without recreation.

moved {
  from = pveguest_download.weed
  to   = module.seaweedfs.pveguest_download.weed
}

moved {
  from = pveguest_file.s3_config
  to   = module.seaweedfs.pveguest_file.s3_config
}

moved {
  from = pveguest_file.unit
  to   = module.seaweedfs.pveguest_file.unit
}

moved {
  from = pveguest_systemd_unit.seaweedfs
  to   = module.seaweedfs.pveguest_systemd_unit.seaweedfs
}
