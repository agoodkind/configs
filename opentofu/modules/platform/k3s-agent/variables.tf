variable "guest" {
  type = object({
    node     = string
    vmid     = number
    hostname = string
  })
}

variable "server_ipv6" {
  type = string
}

variable "artifact" {
  type = object({
    url    = string
    sha256 = string
  })
}

variable "taints" {
  type = list(string)
}

variable "server_ca_hash" {
  description = "SHA-256 fingerprint of the K3s server CA."
  type        = string
}

variable "enrollment_expires_at" {
  description = "RFC3339 deadline for this worker enrollment. Null skips enrollment."
  type        = string
  default     = null
}

variable "build_uuid" {
  type = string
}

variable "registry_credentials" {
  type = object({
    username = string
    token    = string
  })
  sensitive = true
  ephemeral = true
}

variable "registry_credentials_version" {
  type = number
}
