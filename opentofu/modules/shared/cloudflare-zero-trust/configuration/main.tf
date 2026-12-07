output "service_mapping" { value = {} }
locals {
  all_connectors = concat(values(local.tack_connectors), values(local.terrakube_connectors))
  node_hypervisors = {
    for node, items in { for connector in local.all_connectors : connector.guest.node => connector.hypervisor... } :
    node => items[0]
  }
  lock_targets = {
    "lock_free_types" = ["cloudflare_zero_trust_device_custom_profile", "cloudflare_zero_trust_device_managed_networks", "cloudflare_zero_trust_tunnel_cloudflared", "cloudflare_zero_trust_tunnel_cloudflared_route", "cloudflare_zero_trust_tunnel_cloudflared_config"]
    module_key_hosts = {
      "module.tack_cloudflared"      = { for environment, connector in local.tack_connectors : environment => connector.guest.hostname }
      "module.terrakube_cloudflared" = { for environment, connector in local.terrakube_connectors : environment => connector.guest.hostname }
    }
    node_hosts  = { for node in keys(local.node_hypervisors) : node => node }
    guest_hosts = { for connector in local.all_connectors : "${connector.guest.node}/${connector.guest.vmid}" => connector.guest.hostname }
    lock_endpoints = merge(
      { for node, hypervisor in local.node_hypervisors : node => { user = "root", address = hypervisor.address } },
      { for connector in local.all_connectors : connector.guest.hostname => { user = "root", address = connector.guest.address } },
    )
  }
}
output "lock_targets" { value = local.lock_targets }

output "managed_guests" { value = {} }
output "guest_locks" { value = [for connector in local.all_connectors : connector.guest.service_key] }
output "keyed_guest_locks" {
  value = {
    "module.tack_cloudflared"      = { for environment, connector in local.tack_connectors : environment => connector.guest.service_key }
    "module.terrakube_cloudflared" = { for environment, connector in local.terrakube_connectors : environment => connector.guest.service_key }
  }
}
