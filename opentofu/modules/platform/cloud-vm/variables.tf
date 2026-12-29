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
    ipv6_cidr         = optional(string)
    ipv6_gateway      = optional(string)
    wait_for_ipv4     = optional(bool, true)
    dns_servers       = list(string)
    datastore_id      = string
    image_datastore   = string
    snippet_datastore = string
    pool_id           = optional(string)
  })
}

variable "cloud_image" {
  description = "Immutable Debian cloud image URL, file name, and published SHA-512 checksum."
  type = object({
    url       = string
    file_name = string
    sha512    = string
  })
}

variable "shared_cloud_image_id" {
  description = "Existing Proxmox image to import when cloud_image is null."
  type        = string
  default     = null
}

variable "network_data_file_id" {
  description = "Proxmox snippet containing the cloud-init network configuration."
  type        = string
  default     = null
}

variable "vm_capacity" {
  description = "Set VM cores, memory in MiB, root disk size in GiB, and additional disks by interface."
  type = object({
    cores      = number
    memory_mib = number
    disk_gib   = number
    data_disks = optional(map(object({
      datastore_id = string
      size_gib     = number
      serial       = string
      backup       = bool
      replicate    = bool
    })), {})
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
