# This file defines derived secret paths, payloads, maps, and Helm values that Tack cluster resources read to write deployer tokens and configure optional FoundationDB backups.

locals {
  deployer_token_secret_path = format(local.secret_path_format, var.secret_prefix, var.deployer_token_title)
  deployer_token_payload     = jsonencode({ value = kubernetes_secret_v1.tack_deployer_token.data.token })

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
