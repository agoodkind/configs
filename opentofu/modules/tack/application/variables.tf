variable "guest" {
  description = "Proxmox VM identity, network addresses, and disk storage."
  type = object({
    node              = string
    node_name         = string
    vmid              = number
    hostname          = string
    service_key       = string
    bridge            = optional(string)
    mac_address       = string
    ipv4_cidr         = optional(string)
    ipv4_gateway      = optional(string)
    ipv6_cidr         = string
    ipv6_gateway      = optional(string)
    dns_servers       = list(string)
    datastore_id      = string
    image_datastore   = string
    snippet_datastore = string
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
