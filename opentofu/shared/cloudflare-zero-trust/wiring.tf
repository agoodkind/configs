# This file defines tunnel connector and ingress locals that shared/cloudflare-zero-trust uses to wire Cloudflare Tunnels.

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

  cloudflared_image = module.artifacts.cloudflared_image

  tack_ingress = concat([
    for hostname in concat(["tack.goodkind.io", "tack.home.goodkind.io"], sort(keys(module.contracts.tack_domain_aliases))) : {
      hostname       = hostname
      service        = local.tack_application_identities.prod.origin
      origin_request = { http_host_header = "tack.home.goodkind.io" }
    }
  ], [{ service = "http_status:404" }])

  terrakube_domain = "tf.infra.goodkind.io"
  terrakube_ingress = [
    {
      hostname       = "dashboard.${local.terrakube_domain}"
      service        = "http://terrakube-proxy.terrakube.svc.cluster.local.:8080"
      origin_request = { http_host_header = "dashboard.${local.terrakube_domain}" }
    },
    {
      hostname       = "hooks.${local.terrakube_domain}"
      service        = "http://terrakube-proxy.terrakube.svc.cluster.local.:8081"
      origin_request = { http_host_header = "hooks.${local.terrakube_domain}" }
    },
    {
      service = "http_status:404"
    },
  ]
}
