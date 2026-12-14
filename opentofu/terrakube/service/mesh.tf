# This file defines Cloudflare Mesh instance settings that terrakube/service supplies to module.cloudflare_mesh.

locals {
  cloudflare_mesh = {
    namespace     = local.namespace
    image         = module.artifacts.cloudflare_mesh_image
    token_version = 1
  }
}
