# This file declares ephemeral bootstrap credential inputs that secrets/service reads from Terrakube workspace variables without storing secrets in OpenTofu state.

variable "k8s_cluster_ca_certificate" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "k8s_deployer_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "cloudflare_service_api_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "secrets_unseal_key" {
  type      = string
  sensitive = true
  ephemeral = true
}
