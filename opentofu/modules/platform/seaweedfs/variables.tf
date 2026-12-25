# This file defines input variables that SeaweedFS workspaces pass to platform/seaweedfs to target a guest and configure S3 identities.

variable "guest" {
  description = "Proxmox guest target for SeaweedFS."
  type = object({
    node    = string
    vmid    = number
    kind    = string
    address = string
  })
}

variable "identities" {
  description = "SeaweedFS S3 identities with credentials and bucket actions."
  type = list(object({
    name       = string
    access_key = string
    secret_key = string
    actions    = list(string)
  }))
  sensitive = true
  ephemeral = true
}

variable "s3_config_version" {
  description = "Increment this public version when S3 identities or credentials change."
  type        = number
}
