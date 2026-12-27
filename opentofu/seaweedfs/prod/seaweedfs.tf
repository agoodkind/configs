# This file defines S3 configuration version and identity locals that seaweedfs/prod passes to platform/seaweedfs.

locals {
  s3_config_version = 4

  s3_identities = [
    {
      name       = "tack-prod"
      access_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_access_key.data.value))
      secret_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_secret_key.data.value))
      actions = [
        "Admin:tack-backups",
        "Read:tack-backups",
        "Write:tack-backups",
        "List:tack-backups",
        "Admin:tack-audit-archive",
        "Read:tack-audit-archive",
        "Write:tack-audit-archive",
        "List:tack-audit-archive",
      ]
    },
    {
      name       = "tack-tidb-prod"
      access_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.tack_tidb_prod_s3_access_key.data.value))
      secret_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.tack_tidb_prod_s3_secret_key.data.value))
      actions = [
        "Read:tack-backups",
        "Write:tack-backups",
        "List:tack-backups",
      ]
    },
  ]
}
