# This file declares provider requirements and inputs that Kubernetes clusters pass to platform/cloudflare-mesh to join Cloudflare Mesh.

terraform {
  required_version = ">= 1.11"
  required_providers {
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
  }
}

variable "namespace" {
  description = "Kubernetes namespace where this Cloudflare Mesh instance runs."
  type        = string
}

variable "name" {
  description = "Resource name prefix for this Cloudflare Mesh Secret and StatefulSet."
  type        = string
  default     = "cloudflare-mesh"
}

variable "image" {
  description = "Pinned container image reference for cloudflare/mesh."
  type        = string
}

variable "token" {
  description = "Cloudflare Mesh node token for this cluster instance."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "token_version" {
  description = "Increment this revision when rotating the Cloudflare Mesh node token."
  type        = number
}

variable "storage_size" {
  description = "PersistentVolumeClaim size for /var/lib/cloudflare-warp registration state."
  type        = string
  default     = "1Gi"
}

variable "srcnat_enabled" {
  description = "Enable source NAT inside the Cloudflare Mesh container for pod return traffic."
  type        = bool
  default     = true
}
