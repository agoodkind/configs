variable "registry_credentials" {
  description = "Protected GHCR pull credential for the native k3s registry configuration."
  type = object({
    username = string
    token    = string
  })
  sensitive = true
  ephemeral = true
}

variable "registry_credentials_version" {
  description = "Increment this version when the protected GHCR credential changes."
  type        = number
}
