# This file defines default virtual network Cloudflare Tunnel routes that WARP clients and Cloudflare Mesh nodes use to connect to Collingwood monitoring-k3s-1 and its ClusterIP services.

locals {
  monitoring_tunnel_name           = "monitoring-collingwood"
  monitoring_tunnel_is_deleted     = false
  monitoring_default_vnet_id       = "8a034fb6-d06e-4c08-a567-7860e351635e"
  monitoring_host_ipv6_id          = "146"
  monitoring_service_cidr          = "fd42:6d6f:6e69:200::/112"
  monitoring_host_route_comment    = "Collingwood monitoring-k3s-1 via monitoring-collingwood"
  monitoring_service_route_comment = "Collingwood monitoring K3s ClusterIPs via monitoring-collingwood"
  monitoring_host_description      = "Collingwood monitoring host"
  monitoring_service_description   = "Collingwood monitoring K3s services"
}

data "cloudflare_zero_trust_tunnel_cloudflared" "monitoring" {
  provider = cloudflare.tunnels

  account_id = module.contracts.cloudflare_account_id
  filter = {
    name       = local.monitoring_tunnel_name
    is_deleted = local.monitoring_tunnel_is_deleted
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_route" "monitoring" {
  provider = cloudflare.tunnel_routes
  for_each = local.monitoring_default_routes

  account_id         = module.contracts.cloudflare_account_id
  network            = each.value.network
  tunnel_id          = data.cloudflare_zero_trust_tunnel_cloudflared.monitoring.id
  virtual_network_id = local.monitoring_default_vnet_id
  comment            = each.value.comment
}
