# This file defines Cloudflare Mesh settings that terrakube/service passes to K3s.

locals {
  cloudflare_mesh = {
    namespace     = local.namespace
    image         = module.artifacts.cloudflare_mesh_image
    token_version = 1
  }
}
