variable "namespace" {
  description = "Existing Kubernetes namespace with privileged Pod Security Admission."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.namespace) != ""
    error_message = "Specify the existing namespace containing the Proxmox configuration Secret."
  }
}

variable "release_name" {
  description = "Helm release name for the Proxmox CSI driver."
  type        = string
  default     = "proxmox-csi-plugin"
  nullable    = false
}

variable "config_secret" {
  description = "Existing Secret containing the Proxmox cluster configuration."
  type = object({
    name = string
    key  = optional(string, "config.yaml")
  })
  nullable = false

  validation {
    condition     = trimspace(var.config_secret.name) != "" && trimspace(var.config_secret.key) != ""
    error_message = "Specify the Proxmox configuration Secret name and data key."
  }
}

variable "region" {
  description = "Proxmox cluster region matching the configuration Secret and Kubernetes node labels."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.region) != ""
    error_message = "Specify the Proxmox cluster region."
  }
}

variable "zones" {
  description = "Proxmox nodes providing the selected datastore."
  type        = set(string)
  nullable    = false

  validation {
    condition     = length(var.zones) > 0 && alltrue([for zone in var.zones : trimspace(zone) != ""])
    error_message = "Specify at least one Proxmox node that provides the datastore."
  }
}

variable "datastore_id" {
  description = "Proxmox datastore ID for dynamically provisioned disks."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.datastore_id) != ""
    error_message = "Specify the Proxmox datastore ID."
  }
}

variable "storage_class_name" {
  description = "Kubernetes StorageClass name for retained Proxmox disks."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.storage_class_name) != ""
    error_message = "Specify the retained StorageClass name."
  }
}

variable "filesystem" {
  description = "Filesystem for dynamically provisioned disks."
  type        = string
  default     = "ext4"
  nullable    = false

  validation {
    condition     = contains(["ext4", "xfs"], var.filesystem)
    error_message = "Select ext4 or xfs for the disk filesystem."
  }
}

variable "kubelet_directory" {
  description = "Kubelet directory used by the Kubernetes nodes."
  type        = string
  default     = "/var/lib/kubelet"
  nullable    = false
}
