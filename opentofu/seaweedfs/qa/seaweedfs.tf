# This file defines S3 configuration version and identity locals that seaweedfs/qa passes to platform/seaweedfs.

locals {
  s3_config_version = 1

  s3_identities = [
    {
      name       = "tack-qa"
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
      name       = "tack-tidb-qa"
      access_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.tack_tidb_qa_s3_access_key.data.value))
      secret_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.tack_tidb_qa_s3_secret_key.data.value))
      actions = [
        "Read:tack-backups",
        "Write:tack-backups",
        "List:tack-backups",
      ]
    },
  ]
}

resource "pveguest_file" "state_directory" {
  node    = local.seaweedfs.node
  vmid    = local.seaweedfs.vmid
  kind    = local.seaweedfs.kind
  path    = "/etc/systemd/system/seaweedfs.service.d/storage.conf"
  mode    = "0644"
  content = file("${path.module}/storage.conf")
}
