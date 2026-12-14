# This file declares Terrakube's Cloudflare Mesh instance that connects Terrakube VM 126 K3s to system-wide Cloudflare Mesh routing.

locals {
  cloudflare_mesh_token_version = 1
}

module "artifacts" {
  source = "../../modules/configuration/artifacts"
}

module "cloudflare_mesh" {
  source = "../../modules/platform/cloudflare-mesh"

  namespace     = local.namespace
  image         = module.artifacts.cloudflare_mesh_image
  token         = ephemeral.onepassword_item.mesh_node_token.password
  token_version = local.cloudflare_mesh_token_version

  depends_on = [pveguest_file.namespace]
}
