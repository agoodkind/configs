locals {
  inventory = yamldecode(file("${path.module}/../../../../inventory.yaml"))
  tack_connectors = { for name, guest in local.inventory.vms["tack/prod"] : "prod" => {
    connector_count = 2
    token_version   = 1
    guest = {
      node        = local.inventory.host.name
      node_name   = local.inventory.host.name
      vmid        = guest.vmid
      service_key = name
      hostname    = join(".", [name, local.inventory.host.guest_network, local.inventory.site, local.inventory.domain])
      ipv6_cidr   = guest.ipv6_cidr
      dns_servers = local.inventory.host.dns_servers
    }
    hypervisor = {
      address   = join(".", [local.inventory.host.endpoint, local.inventory.host.name, local.inventory.host.network, local.inventory.site, local.inventory.domain])
      node_name = local.inventory.host.name
    }
  } if guest.k3s == "init" }
}

output "tack_connectors" { value = local.tack_connectors }

output "tack_application_identities" {
  value = {
    prod = merge(local.inventory.applications.tack, {
      connector_prefix          = "cloudflared"
      connector_manifest_prefix = "tack-cloudflared"
      revision_label            = "tack-revision"
      origin                    = "http://${local.inventory.applications.tack.name}.${local.inventory.applications.tack.namespace}.svc.cluster.local.:${local.inventory.applications.tack.port}"
    })
  }
}

output "cloudflared_image" { value = "docker.io/cloudflare/cloudflared@sha256:4955524aeaa379e154023d5a027c250f7b35041a2e7e950cf13f144bc9b9c5ba" }
