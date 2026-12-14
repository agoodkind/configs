# This file defines container image digests that OpenTofu platform modules share across clusters.

output "cloudflared_image" {
  value = "docker.io/cloudflare/cloudflared@sha256:4955524aeaa379e154023d5a027c250f7b35041a2e7e950cf13f144bc9b9c5ba"
}

output "cloudflare_mesh_image" {
  value = "docker.io/cloudflare/mesh:2026.10.0@sha256:19d8a76ab667c14e399266fe301081f6913fefa0e40b35b2adc58452878ed365"
}
