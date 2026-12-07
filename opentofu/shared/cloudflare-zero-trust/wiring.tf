# This file defines shared module lookups and connector wiring that shared/cloudflare-zero-trust uses to assemble Tack tunnel resources.

module "tack_application" {
  source = "../../modules/configuration/tack/application"
}

module "artifacts" {
  source = "../../modules/configuration/artifacts"
}

locals {
  vp6670 = module.contracts.hosts.vp6670

  tack_connectors = {
    prod = {
      connector_count = 2
      guest = merge(local.vp6670.guests.tack-k3s-1, {
        service_key = local.vp6670.guests.tack-k3s-1.name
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

  tack_application_identities = {
    prod = module.tack_application.identity
  }

  tack_origin       = local.tack_application_identities.prod.origin
  cloudflared_image = module.artifacts.cloudflared_image

  tack_alias_ingress = [
    for hostname in sort(keys(module.contracts.tack_domain_aliases)) : {
      hostname       = hostname
      service        = local.tack_origin
      origin_request = { http_host_header = local.tack_home_hostname }
    }
  ]
}
