terraform {
  required_version = ">= 1.11"
}

output "cloudflared_image" {
  value = "docker.io/cloudflare/cloudflared@sha256:4955524aeaa379e154023d5a027c250f7b35041a2e7e950cf13f144bc9b9c5ba"
}
