# This file defines input variables that Tack deployment workspaces pass to configure Kubernetes databases, backup jobs, secrets, and application releases.

variable "namespace" {
  description = "Kubernetes namespace for Tack workloads and secrets."
  type        = string
}

variable "chart_repository" {
  description = "Helm chart repository URL for Tack charts."
  type        = string
}

variable "chart_version" {
  description = "Version of Tack Helm charts to install."
  type        = string
}

variable "storage_class" {
  description = "Kubernetes storage class name for stateful workloads."
  type        = string
}

variable "tidb" {
  description = "Optional TiDB cluster release and backup configuration."
  type = object({
    release_name           = optional(string, "tack-tidb")
    chart_name             = optional(string, "tack-tidb")
    fault_domain_label     = optional(string, "kubernetes.io/hostname")
    pd_storage             = optional(string, "10Gi")
    tikv_replicas          = optional(number, 3)
    tikv_storage           = string
    tidb_replicas          = optional(number, 2)
    backup_secret_name     = optional(string, "tack-tidb-backup")
    backup_secret_revision = number
    backup = object({
      schedule  = string
      retention = string
      endpoint  = string
      bucket    = string
      prefix    = string
      region    = string
    })
  })
  default = null
}

variable "tidb_backup_credentials" {
  description = "Write-only S3 access and secret keys for TiDB backups."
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

variable "tidb_restore" {
  description = "Optional TiDB restore cluster release configuration."
  type = object({
    release_name       = optional(string, "tack-tidb-restore")
    chart_name         = optional(string, "tack-tidb")
    fault_domain_label = optional(string, "kubernetes.io/hostname")
    pd_storage         = optional(string, "10Gi")
    tikv_replicas      = optional(number, 3)
    tikv_storage       = string
    tidb_replicas      = optional(number, 1)
    backup_secret_name = optional(string, "tack-tidb-backup")
    endpoint           = string
    bucket             = string
    region             = string
    restore_name       = string
    source_cluster     = string
    snapshot_prefix    = string
    log_prefix         = optional(string, "")
    restored_at        = optional(string, "")
  })
  default = null
}

variable "kafka" {
  description = "Optional Kafka cluster release configuration."
  type = object({
    release_name = optional(string, "tack-kafka")
    chart_name   = optional(string, "tack-kafka")
    storage_size = string
  })
  default = null
}

variable "foundationdb" {
  description = "Optional FoundationDB cluster release configuration."
  type = object({
    release_name    = optional(string, "tack-foundationdb")
    chart_name      = optional(string, "tack-foundationdb")
    redundancy_mode = string
    storage_size    = string
    cpu_request     = string
    memory_request  = string
  })
  default = null
}

variable "seaweedfs_backup" {
  description = "Optional SeaweedFS backup release configuration."
  type = object({
    release_name     = optional(string, "tack-seaweedfs-backup")
    chart_name       = optional(string, "tack-seaweedfs-backup")
    source_filer     = string
    source_path      = optional(string, "/")
    destination_grpc = string
    destination_path = optional(string, "/backup")
    initial_snapshot = optional(bool, false)
    security_secret  = optional(string, "")
  })
  default = null
}

variable "application" {
  description = "Tack application, consumer, and migration Helm release configuration."
  type = object({
    release_name       = optional(string, "tack")
    chart_name         = optional(string, "tack")
    environment        = string
    sql_backend        = string
    workloads_enabled  = optional(bool, true)
    migrations_enabled = optional(bool, false)
    server_image       = string
    consumer_image     = optional(string, "")
    kafka_bootstrap    = string
    audit_topic        = optional(string, "audit.events.v1")
    foundationdb = object({
      config_map = optional(string, "")
      secret     = optional(string, "")
      key        = string
    })
    ledger_ca = optional(object({
      config_map_name = optional(string, "")
      key             = optional(string, "ca.crt")
      pem             = optional(string, "")
      }), {
      config_map_name = ""
      key             = "ca.crt"
      pem             = ""
    })
    host_aliases = optional(list(object({
      ip        = string
      hostnames = list(string)
    })), [])
    settings = optional(map(string), {})
    app = object({
      enabled              = optional(bool, true)
      replicas             = number
      identity             = string
      secret_name          = string
      secret_revision      = number
      secret_versions_json = string
      settings             = map(string)
      resources = object({
        requests = map(string)
        limits   = map(string)
      })
    })
    consumer = object({
      enabled              = bool
      replicas             = optional(number, 1)
      secret_name          = optional(string, "")
      secret_revision      = optional(number, 1)
      secret_versions_json = optional(string, "")
      settings             = optional(map(string), {})
      resources = optional(object({
        requests = optional(map(string), {})
        limits   = optional(map(string), {})
      }), {})
    })
    migrations = optional(object({
      identity             = optional(string, "")
      secret_name          = optional(string, "")
      secret_revision      = optional(number, 1)
      initialize_roles     = optional(bool, false)
      role_secret_name     = optional(string, "")
      role_secret_revision = optional(number, 1)
      seed                 = optional(bool, false)
      seed_secret_name     = optional(string, "")
      seed_secret_revision = optional(number, 1)
      seed_settings        = optional(map(string), {})
      settings             = optional(map(string), {})
      resources = optional(object({
        requests = optional(map(string), {})
        limits   = optional(map(string), {})
        }), {
        requests = {}
        limits   = {}
      })
      }), {
      identity             = ""
      secret_name          = ""
      secret_revision      = 1
      initialize_roles     = false
      role_secret_name     = ""
      role_secret_revision = 1
      seed                 = false
      seed_secret_name     = ""
      seed_secret_revision = 1
      seed_settings        = {}
      settings             = {}
      resources = {
        requests = {}
        limits   = {}
      }
    })
  })
}

variable "app_secret_data" {
  description = "Write-only secret data for Tack application pods."
  type        = map(string)
  default     = {}
  sensitive   = true
  ephemeral   = true
}

variable "consumer_secret_data" {
  description = "Write-only secret data for Tack audit consumer pods."
  type        = map(string)
  default     = {}
  sensitive   = true
  ephemeral   = true
}

variable "migration_secret_data" {
  description = "Write-only secret data for Tack migration jobs."
  type        = map(string)
  default     = {}
  sensitive   = true
  ephemeral   = true
}

variable "role_secret_data" {
  description = "Write-only secret data for Tack role initialization jobs."
  type        = map(string)
  default     = {}
  sensitive   = true
  ephemeral   = true
}

variable "seed_secret_data" {
  description = "Write-only secret data for Tack seed jobs."
  type        = map(string)
  default     = {}
  sensitive   = true
  ephemeral   = true
}
