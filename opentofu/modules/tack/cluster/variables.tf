# This file defines 1Password deployer token, TiDB Operator version, and FoundationDB operator backup inputs that Tack cluster workspaces supply to module.tack_cluster.

variable "deployer_token_vault_id" {
  description = "1Password vault ID where tack-deployer token items are stored."
  type        = string
}

variable "deployer_token_title" {
  description = "1Password item title for a cluster's tack-deployer token."
  type        = string
}

variable "tidb_operator_chart_version" {
  description = "Published tidb-operator chart version that this cluster installs."
  type        = string
}

variable "fdb_backup" {
  description = "Optional FoundationDB operator backup credentials secret and blobstore host configuration."
  type = object({
    host            = string
    secret_name     = optional(string, "tack-foundationdb-operator-backup")
    secret_key      = optional(string, "credentials")
    secret_revision = optional(number, 1)
  })
  default = null
}

variable "fdb_backup_credentials" {
  description = "Write-only S3 access and secret keys for FoundationDB operator backup management."
  type = object({
    access_key = string
    secret_key = string
  })
  default = {
    access_key = ""
    secret_key = ""
  }
  sensitive = true
  ephemeral = true
}
