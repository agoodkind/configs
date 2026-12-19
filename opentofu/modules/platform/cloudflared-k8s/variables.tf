# This file defines variables for a Kubernetes-native cloudflared tunnel connector module.

variable "namespace" {
  type = string
}

variable "name" {
  type    = string
  default = "cloudflared"
}

variable "image" {
  type = string
}

variable "replicas" {
  type    = number
  default = 1
}

variable "token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "token_version" {
  type = number
}
