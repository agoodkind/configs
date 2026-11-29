variable "metadata" {
  description = "Secret identity and nonsecret Kubernetes metadata."
  type = object({
    name        = string
    namespace   = string
    labels      = optional(map(string), {})
    annotations = optional(map(string), {})
  })
  nullable = false

  validation {
    condition     = trimspace(var.metadata.name) != "" && trimspace(var.metadata.namespace) != ""
    error_message = "Specify the Secret name and namespace."
  }
}

variable "type" {
  description = "Kubernetes Secret type."
  type        = string
  default     = "Opaque"
  nullable    = false
}

variable "data" {
  description = "Secret values supplied only for the current OpenTofu operation."
  type        = map(string)
  sensitive   = true
  ephemeral   = true
  nullable    = false
}

variable "revision" {
  description = "Positive integer incremented whenever Secret values change."
  type        = number
  nullable    = false

  validation {
    condition     = var.revision >= 1 && var.revision == floor(var.revision)
    error_message = "Specify a positive integer Secret revision."
  }
}
