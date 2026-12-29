# This file defines optional container registry configuration that k3s-runtime installs on K3s nodes.

locals {
  ghcr_registry_host = "ghcr.io"
}

resource "pveguest_file" "registry" {
  node = var.guest.node
  vmid = var.guest.vmid
  kind = "qemu"
  path = "/etc/rancher/k3s/registries.yaml"
  mode = "0600"
  content_wo = yamlencode({
    configs = local.registry_configs
  })
  content_wo_version = var.registry_credentials_version
}
