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
  source               = "../../modules/vp6670/guest-network"
  for_each             = { for key in concat(tolist(module.configuration.guest_keys), ["tack_k3s"]) : key => module.configuration.placement.guest_networks[key] }
  guest                = each.value
  phase                = contains(var.staged_guest_ids, each.value.vmid) ? "staged" : "active"
  dns_servers          = module.configuration.placement.guest.dns_servers
  ipv6_proxy_neighbors = each.key == "tack" ? [local.k3s_kafka_address, local.audit_consumer_address] : null
}
