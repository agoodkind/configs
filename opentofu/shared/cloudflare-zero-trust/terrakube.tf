# This file defines a Cloudflare Mesh WARP connector that shared/cloudflare-zero-trust uses to link Collingwood control-plane K3s nodes to cross-region subnets.

locals {
  terrakube_mesh_connector_name = "terrakube-mesh"
}

resource "cloudflare_zero_trust_tunnel_warp_connector" "terrakube" {
  provider = cloudflare.warp_connector

  account_id = module.contracts.cloudflare_account_id
  name       = local.terrakube_mesh_connector_name
}
