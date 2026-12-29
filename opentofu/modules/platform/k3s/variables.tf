variable "servers" {
  description = "Map of K3s server guests keyed by guest name."
  type = map(object({
    node     = string
    vmid     = number
    hostname = string
    address  = string
  }))
}

variable "agents" {
  description = "Map of K3s agent worker guests keyed by guest name."
  type = map(object({
    node        = string
    vmid        = number
    hostname    = string
    address     = string
    node_labels = optional(list(string), [])
    node_taints = optional(list(string), [])
  }))
  default = {}
}

variable "taint_control_plane" {
  description = "Apply the control-plane NoSchedule taint to K3s server nodes when worker agents are present."
  type        = bool
  default     = true
}

variable "initial_server" {
  description = "Key in var.servers that initializes embedded etcd; defaults to the first key alphabetically."
  type        = string
  default     = null
}

variable "ca_hash" {
  description = "Cluster CA certificate SHA-256 hash used by non-initial servers to authenticate against the initial server."
  type        = string
  default     = null
}

variable "tls_sans" {
  description = "Additional hostnames or IP addresses added to each K3s server API certificate."
  type        = list(string)
  default     = []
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
  description = "Distinct Pod and Service CIDRs (IPv6 primary, optional IPv4 secondary) and the CoreDNS Service address."
  type = object({
    pod_cidr     = string
    service_cidr = string
    dns_address  = string
    ipv4 = optional(object({
      node_cidr    = string
      pod_cidr     = string
      service_cidr = string
    }))
  })
}

variable "snapshot" {
  description = "Existing S3 endpoint, bucket, isolated folder, and optional region."
  type = object({
    endpoint = string
    bucket   = string
    folder   = string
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

variable "snapshots_enabled" {
  description = "Enable scheduled embedded etcd snapshots and their S3 destination."
  type        = bool
}

variable "enable_servicelb" {
  description = "Keep K3s built-in Klipper ServiceLB enabled for LoadBalancer services."
  type        = bool
  default     = false
}

variable "oidc" {
  description = "Optional OpenID Connect authentication settings passed to kube-apiserver."
  type = object({
    issuer_url     = string
    client_id      = string
    username_claim = optional(string, "email")
    groups_claim   = optional(string, "groups")
  })
  default = null
}
