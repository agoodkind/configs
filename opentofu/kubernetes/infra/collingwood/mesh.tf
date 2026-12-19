# This file defines Cloudflare Mesh namespace and token revision settings that kubernetes/infra/collingwood deploys for cross-region routing.

locals {
  cloudflare_mesh_namespace     = "kube-system"
  cloudflare_mesh_token_version = 1
}
