# Accept VM rollout settings and credentials shared across installations.

terraform {
  required_providers {
    proxmox  = { source = "bpg/proxmox" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest" }
  }
}

variable "installation" { type = string }

variable "deployment" {
  type = object({
    active_servers    = set(string)
    stopped_guest_ids = set(number)
    bootstrap         = bool
    server_ca_hash    = string
  })
}

variable "credentials" {
  type = object({
    server_token = string
    registry     = object({ username = string, token = string })
    snapshot     = object({ access_key = string, secret_key = string })
  })
  ephemeral = true
  sensitive = true
}

variable "mapping_names" {
  description = "Existing PCI mapping names keyed by host and guest interface."
  type        = map(map(string))
  default     = {}
}
