# Accept one host's storage, physical interfaces, and VM assignments.

variable "host" {
  type = object({ key = string, node_name = string, image_datastore = string })
}

variable "cloud_image" {
  type = object({ file_name = string, url = string, sha512 = string })
}

variable "sriov_interface" {
  type    = string
  default = null
}

variable "guests" {
  type = map(object({ vf_index = optional(number) }))

  validation {
    condition     = var.sriov_interface == null || alltrue([for guest in var.guests : guest.vf_index != null])
    error_message = "Assign a VF index to every VM on an SR-IOV host."
  }
}

variable "mapping_names" {
  description = "Existing PCI mapping names to retain during resource moves."
  type        = map(string)
  default     = {}
}
