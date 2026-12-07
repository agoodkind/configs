# This file defines module lookups, connector map shaping, and alias ingress assembly that shared/cloudflare-zero-trust uses to wire Tack tunnel resources.

module "tack_application" {
  source = "../../modules/configuration/tack/application"
}

module "artifacts" {
  source = "../../modules/configuration/artifacts"
}

locals {
  tack_identity     = module.tack_application.identity
  tack_origin       = local.tack_identity.origin
  cloudflared_image = module.artifacts.cloudflared_image

  tack_connectors = {
    prod = {
      connector_count = local.tack_connector.connector_count
      token_version   = local.tack_connector.token_version
      guest = {
        node        = local.tack_connector.guest.node
        vmid        = local.tack_connector.guest.vmid
        dns_servers = local.tack_connector.host.dns_servers
      }
      hypervisor = {
        api_endpoint = local.tack_connector.host.api_endpoint
        node_name    = local.tack_connector.host.name
      }
    }
  }

  tack_alias_ingress = [
    for hostname in sort(keys(module.contracts.tack_domain_aliases)) : {
      hostname       = hostname
      service        = local.tack_origin
      origin_request = { http_host_header = local.tack_home_hostname }
    }
  ]

  tack_ingress = concat(
    local.tack_primary_ingress,
    local.tack_alias_ingress,
    [{ service = "http_status:404" }],
  )
}
