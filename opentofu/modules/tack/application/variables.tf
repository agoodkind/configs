variable "guest" {
  description = "Proxmox node and VM ID of the k3s server that runs Tack."
  type = object({
    node = string
    vmid = number
  })
}

variable "application" {
  description = "Immutable application image, runtime environment, database host aliases, and public ledger CA."
  type = object({
    image         = string
    environment   = map(string)
    ledger_hosts  = map(string)
    ledger_ca_pem = string
  })
}

variable "application_secrets" {
  description = "Protected application credentials, search CA, and initial FoundationDB descriptor."
  type = object({
    database_url       = string
    audit_operator_dsn = string
    search_password    = string
    search_cursor_key  = string
    search_ca          = string
    fdb_bootstrap      = string
  })
  sensitive = true
  ephemeral = true
}

variable "application_secret_versions" {
  description = "Increment each version when its protected application file changes."
  type = object({
    database_url       = number
    audit_operator_dsn = number
    search_password    = number
    search_cursor_key  = number
    search_ca          = number
    fdb_bootstrap      = number
  })
}

variable "application_replicas" {
  description = "Set the number of Tack application Pods. A single replica updates without a surge."
  type        = number
}

variable "identity" {
  type = object({ namespace = string, name = string, port = number })
}

variable "application_strategy" {
  type = string
}

variable "cluster_ip" {
  description = "Static IPv6 ClusterIP assigned to the Tack application Service."
  type        = string
}
