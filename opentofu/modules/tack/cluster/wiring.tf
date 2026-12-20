# This file defines derived maps and Helm values that Tack cluster operator resources read to configure optional FoundationDB backups.

locals {
  fdb_backup_secrets = {
    for backup in [var.fdb_backup] :
    backup.secret_name => backup
    if backup != null
  }

  fdb_operator_backup_values = {
    for backup in [var.fdb_backup] :
    local.fdb_backup_values_key => {
      enabled = local.fdb_backup_enabled
      credentials = {
        secretName = backup.secret_name
        key        = backup.secret_key
      }
    }
    if backup != null
  }

  fdb_operator_helm_values = merge(
    local.fdb_operator_base_values,
    local.fdb_operator_backup_values,
  )
}
