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

variable "k3s_artifact" {
  description = "Immutable k3s version, binary URL, and published SHA-256 checksum."
  type = object({
    version = string
    url     = string
    sha256  = string
  })
}

variable "cluster_network" {
  description = "Distinct IPv6-only Pod and Service CIDRs and the CoreDNS Service address."
  type = object({
    pod_cidr     = string
    service_cidr = string
    dns_address  = string
  })
}

variable "snapshot" {
  description = "Existing S3 endpoint, bucket, isolated folder, optional CA PEM, and optional region."
  type = object({
    endpoint = string
    bucket   = string
    folder   = string
    ca_pem   = optional(string)
    region   = optional(string)
    insecure = optional(bool, false)
  })
  default = null
}

variable "snapshot_credentials" {
  description = "Ephemeral S3 credentials from the encrypted credential source."
  type = object({
    access_key = string
    secret_key = string
  })
  sensitive = true
  ephemeral = true
  default   = null
}

variable "snapshot_credentials_version" {
  description = "Increment this version when the protected S3 credentials change."
  type        = number
  default     = 1
}

variable "server_token" {
  description = "Ephemeral k3s server token preserved separately in the encrypted credential source."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "server_token_version" {
  description = "Increment this version when the protected server token file changes."
  type        = number
}

variable "agent_token" {
  type      = string
  sensitive = true
  ephemeral = true
  default   = null
}

variable "agent_token_version" {
  type    = number
  default = null
}

variable "snapshots_enabled" {
  description = "Enable scheduled embedded etcd snapshots and their S3 destination."
  type        = bool
}
