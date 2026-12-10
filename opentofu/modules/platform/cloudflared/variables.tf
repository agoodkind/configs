terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest = { source = "dashboard.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.3" }
  }
}

variable "connector_count" {
  description = "Set the number of cloudflared connectors for the cluster."
  type        = number
}

variable "guest" {
  description = "Existing k3s VM identity and node DNS resolvers."
  type = object({
    node        = string
    vmid        = number
    dns_servers = list(string)
  })
}

variable "tunnel_id" {
  description = "Public identity of this cluster's dedicated Cloudflare tunnel."
  type        = string
}

variable "token" {
  description = "Native Cloudflare token for this cluster's tunnel."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "token_version" {
  description = "Increment this public version when rotating the token within one tunnel."
  type        = number
}
