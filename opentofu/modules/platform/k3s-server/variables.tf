# Accept host placement, VM settings, and protected cluster credentials.

terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox  = { source = "bpg/proxmox", version = ">= 0.125.1" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
  }
}

variable "guest" {
  type = object({
    node              = string
    node_name         = string
    vmid              = number
    hostname          = string
    service_key       = string
    bridge            = optional(string)
    mac_address       = string
    ipv6_cidr         = string
    ipv6_gateway      = optional(string)
    dns_servers       = list(string)
    datastore_id      = string
    image_datastore   = string
    snippet_datastore = string
  })

  validation {
    condition     = length(var.guest.dns_servers) > 0 && alltrue([for address in var.guest.dns_servers : can(cidrhost("${address}/128", 0))])
    error_message = "Supply at least one IPv6 DNS server for K3s guests."
  }
}

variable "cloud_image_id" { type = string }
variable "vm_capacity" { type = object({ cores = number, memory_mib = number, disk_gib = number }) }
variable "recipe" {
  type = object({ tags = list(string), packages = list(string), filename_prefix = string, timezone = string })
}
variable "base" {
  type = object({
    login_dir                                = string
    revision                                 = string
    revision_file                            = string
    scripts_updater_activation_run           = bool
    scripts_updater_randomized_delay_seconds = number
  })
}

variable "pci_mapping" {
  type    = string
  default = null
}
variable "started" { type = bool }
variable "bootstrap" { type = bool }
variable "join_url" {
  type    = string
  default = null

  validation {
    condition     = var.bootstrap || var.join_url != null
    error_message = "Supply a peer URL when joining an existing cluster."
  }
}
variable "server_ca_hash" {
  type    = string
  default = null

  validation {
    condition     = var.bootstrap || can(regex("^[0-9a-f]{64}$", var.server_ca_hash))
    error_message = "Supply the cluster CA hash before joining a server."
  }
}
variable "k3s_artifact" { type = object({ version = string, url = string, sha256 = string }) }
variable "cluster_network" { type = object({ pod_cidr = string, service_cidr = string, dns_address = string }) }
variable "snapshot" {
  type = object({
    endpoint = string
    bucket   = string
    folder   = string
    ca_pem   = optional(string)
    region   = optional(string)
    insecure = optional(bool, false)
  })
  default = null
}
variable "snapshots_enabled" { type = bool }
variable "snapshot_credentials_version" { type = number }
variable "server_token_version" { type = number }
variable "registry_credentials_version" { type = number }

variable "server_token" {
  type      = string
  ephemeral = true
  sensitive = true
}
variable "registry_credentials" {
  type      = object({ username = string, token = string })
  ephemeral = true
  sensitive = true
}
variable "snapshot_credentials" {
  type      = object({ access_key = string, secret_key = string })
  ephemeral = true
  sensitive = true
  default   = null
}
