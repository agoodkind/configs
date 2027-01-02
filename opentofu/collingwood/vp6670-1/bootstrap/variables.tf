# This file declares ephemeral bootstrap credential inputs that vp6670-infra reads from Terrakube workspace variables without storing secrets in OpenTofu state.

variable "proxmox_api_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "proxmox_sriov_api_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "deployment_ssh_key" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "smtp2go_api_key" {
  type      = string
  sensitive = true
  ephemeral = true
}
