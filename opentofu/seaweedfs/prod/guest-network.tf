variable "staged_guest_ids" {
  description = "Stage persistent network settings for these running guests before attachment replacement."
  type        = set(number)
  default     = []
}

variable "stopped_guest_ids" {
  description = "Keep these guests stopped while replacing their network attachments."
  type        = set(number)
  default     = []
}

module "guest_network" {
  source      = "../../modules/vp6670/guest-network"
  for_each    = { for key in ["seaweedfs"] : key => module.configuration.host.guest_networks[key] }
  guest       = each.value
  phase       = contains(var.staged_guest_ids, each.value.vmid) ? "staged" : "active"
  dns_servers = module.configuration.host.guest.dns_servers
}
