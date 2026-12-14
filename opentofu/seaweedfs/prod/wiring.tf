# This file defines module calls that seaweedfs/prod uses to load shared contracts and apply platform/seaweedfs.

module "contracts" {
  source = "../../modules/contracts"
}

module "seaweedfs" {
  source            = "../../modules/platform/seaweedfs"
  guest             = local.seaweedfs
  identities        = local.s3_identities
  s3_config_version = local.s3_config_version
}
