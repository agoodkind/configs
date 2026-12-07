module "vp6670" { source = "../../../../hosts/vp6670" }
module "application" { source = "../../../configuration/tack/application" }
module "artifacts" { source = "../../../configuration/artifacts" }

locals {
  tack_connectors = {
    prod = {
      connector_count = 2
      guest = merge(module.vp6670.guests.tack-k3s-1, {
        service_key = module.vp6670.guests.tack-k3s-1.name
        dns_servers = module.vp6670.host.dns_servers
      })
      token_version = 1
      hypervisor = {
        address      = module.vp6670.host.management_fqdn
        api_endpoint = module.vp6670.host.api_endpoint
        node_name    = module.vp6670.host.name
      }
    }
  }
}

output "tack_connectors" { value = local.tack_connectors }

output "tack_application_identities" {
  value = {
    prod = module.application.identity
  }
}

output "cloudflared_image" { value = module.artifacts.cloudflared_image }
