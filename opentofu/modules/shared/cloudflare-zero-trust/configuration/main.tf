# Configs uses these host addresses to lock guests before updating their Cloudflare
# tunnel connectors.

module "terrakube" { source = "../../../vault/terrakube-prod/configuration" }

output "service_mapping" { value = module.terrakube.service_mapping }
locals {
  hypervisor_locks = [
    { host = "vault", endpoint = module.terrakube.lock_targets.lock_endpoints.vault },
    { host = "suburban", endpoint = module.tack_qa.lock_targets.lock_endpoints.suburban },
  ]
  connector_locks = [
    for connector in values(local.tack_connectors) : {
      host     = connector.guest.hostname
      endpoint = { user = "root", address = split("/", connector.guest.ipv6_cidr)[0] }
    }
  ]

  lock_targets = {
    "lock_free_types" = ["cloudflare_zero_trust_gateway_policy", "cloudflare_zero_trust_device_custom_profile", "cloudflare_zero_trust_device_managed_networks", "cloudflare_zero_trust_tunnel_cloudflared", "cloudflare_zero_trust_tunnel_cloudflared_route", "cloudflare_zero_trust_tunnel_cloudflared_config"]
    module_hosts      = { "module.terrakube_cloudflared" = "vault" }
    module_key_hosts = {
      "module.tack_cloudflared" = { for environment, connector in local.tack_connectors : environment => connector.guest.hostname }
    }
    node_hosts     = { for lock in local.hypervisor_locks : lock.host => lock.host }
    guest_hosts    = { for connector in values(local.tack_connectors) : "${connector.guest.node}/${connector.guest.vmid}" => connector.guest.hostname }
    lock_endpoints = { for lock in concat(local.hypervisor_locks, local.connector_locks) : lock.host => lock.endpoint }
  }
}
output "lock_targets" { value = local.lock_targets }

output "managed_guests" { value = {} }
output "guest_locks" { value = [for connector in values(local.tack_connectors) : connector.guest.service_key] }
output "keyed_guest_locks" { value = {
  "module.tack_cloudflared" = { for environment, connector in local.tack_connectors : environment => connector.guest.service_key }
} }
