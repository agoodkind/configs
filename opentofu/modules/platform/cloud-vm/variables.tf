variable "guest" {
  description = "Proxmox VM identity, network addresses, and disk storage."
  type = object({
    node              = string
    node_name         = string
    vmid              = number
    hostname          = string
    service_key       = string
    bridge            = optional(string)
    mac_address       = string
    ipv4_cidr         = optional(string)
    ipv4_gateway      = optional(string)
    ipv6_cidr         = string
    ipv6_gateway      = optional(string)
    dns_servers       = list(string)
    datastore_id      = string
    image_datastore   = string
    snippet_datastore = string
  })

  validation {
    condition = (
      (var.guest.ipv4_cidr == null || can(cidrnetmask(var.guest.ipv4_cidr))) &&
      can(cidrhost(var.guest.ipv6_cidr, 0)) && strcontains(var.guest.ipv6_cidr, ":") &&
      length(var.guest.dns_servers) > 0
    )
    error_message = "Supply a valid IPv6 CIDR, at least one DNS server, and a valid optional IPv4 CIDR."
  }
}

variable "cloud_image" {
  description = "Immutable Debian cloud image URL, file name, and published SHA-512 checksum."
  type = object({
    url       = string
    file_name = string
    sha512    = string
  })

  validation {
    condition = var.cloud_image == null ? var.shared_cloud_image_id != null : (
      var.shared_cloud_image_id == null &&
      startswith(var.cloud_image.url, "https://") &&
      can(regex("^[a-f0-9]{128}$", var.cloud_image.sha512))
    )
    error_message = "Select an existing image ID or an HTTPS image URL with its 128-character lowercase SHA-512 checksum."
  }
}

variable "shared_cloud_image_id" {
  description = "Existing Proxmox image to import when cloud_image is null."
  type        = string
  default     = null
}

variable "vm_capacity" {
  description = "Set the k3s VM CPU cores, memory in MiB, and root disk size in GiB."
  type = object({
    cores      = number
    memory_mib = number
    disk_gib   = number
  })
}

variable "initialization" {
  type = object({ public_keys = list(string), packages = list(string), filename_prefix = string })
}
variable "tags" { type = list(string) }

variable "pci_mapping" {
  type    = string
  default = null
}

variable "smbios_family" {
  description = "Set the SMBIOS family to expose the Proxmox-generated VM UUID."
  type        = string
  default     = null
}
