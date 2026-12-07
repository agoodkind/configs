# This file defines Terrakube cloudflared connector inputs that shared/cloudflare-zero-trust uses to deploy a tunnel connector on VM 126.

locals {
  terrakube_connectors = {
    prod = {
      connector_count = 1
      guest = merge(local.vp6670.guests.terrakube, {
        service_key = local.vp6670.guests.terrakube.name
        dns_servers = local.vp6670.host.dns_servers
      })
      token_version = 1
      hypervisor = {
        address      = local.vp6670.host.management_fqdn
        api_endpoint = local.vp6670.host.api_endpoint
        node_name    = local.vp6670.host.name
      }
    }
  }
}

output "terrakube_connectors" { value = local.terrakube_connectors }
