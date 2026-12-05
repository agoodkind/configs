# Terrakube uses these releases for its VM, Kubernetes services and OpenTofu jobs.
locals {
  debian_build = "20261130-2678"
  debian_image = "debian-13-generic-amd64-${local.debian_build}.qcow2"
  k3s_version  = "v1.37.3+k3s1"
}

output "cloud_image" {
  value = {
    file_name = local.debian_image
    url       = "https://cloud.debian.org/images/cloud/trixie/${local.debian_build}/${local.debian_image}"
    sha512    = "34df5beb4e112480ee30c205083cc0890ca2b9f27471b15dcf183799c3c5a547ce0b5fa75fcf1447a353ba077a9da1fee2820ef147027a977c57ffc3f8fe7af0"
  }
}

output "k3s_artifact" {
  value = {
    version = local.k3s_version
    url     = "https://github.com/k3s-io/k3s/releases/download/${urlencode(local.k3s_version)}/k3s"
    sha256  = "08ff1663d3e1aa392785c3d8928a33b296ccb6753037e00b490ce35a9810ec3c"
  }
}

output "chart" {
  value = {
    version = "4.7.20"
    sha256  = "f042b74f634c499c5314859590e3963fd0cfa8c36433671d2435c1520cb239ab"
  }
}

output "workload_images" {
  value = {
    postgres = "docker.io/library/postgres:19.0-bookworm@sha256:f8b826440669ad283328d2ac8326682539eddd91867904ad5abf4ec19269d241"
    openldap = "docker.io/bitnamilegacy/openldap:2.6.10-debian-12-r4@sha256:966fd39ed25813890e9bd57dac56def163bbcfe64967e0bae59ab018d505bd93"
    dex      = "ghcr.io/dexidp/dex:v2.46.1@sha256:65b72ca0f4b0bf6d4ada84ec21da8851782563404ac7b8f926923d27ceced9ab"
    nginx    = "docker.io/library/nginx:1.30.8-alpine@sha256:8eb04fe3b385090e9aa02961f77398ad09b6bf33ab07f6669a5bb7acce22c0d3"
  }
}

output "valkey_image_tag" { value = "9.2.1@sha256:1b0f8bddc9e92cfb06880738844dcfab84133c7b6a4825f5379cfcd7b8d53c70" }

output "executor_image" {
  value = {
    repository = "ghcr.io/agoodkind/tofu-workflows-terrakube-executor"
    tag        = "latest"
  }
}

output "cloudflared_image" { value = "docker.io/cloudflare/cloudflared:2026.12.0@sha256:cfe98613e211b393c5dd7dfd7adc4d302a16d87d7601b5f193edf343cc1e0254" }
output "opentofu_version" { value = "1.13.11" }
