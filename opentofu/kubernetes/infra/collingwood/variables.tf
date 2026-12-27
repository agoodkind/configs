# This file declares ephemeral bootstrap credential inputs that kubernetes/infra/collingwood reads from Terrakube workspace variables without storing secrets in OpenTofu state.

variable "proxmox_api_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "k3s_server_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "ghcr_pull_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "cluster_ca_certificate" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "cluster_admin_client_certificate" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "cluster_admin_client_key" {
  type      = string
  sensitive = true
  ephemeral = true
}
