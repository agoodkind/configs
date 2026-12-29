# This file derives optional GHCR registry entries that k3s-runtime writes into registries.yaml.

locals {
  registry_configs = {
    for credentials in [var.registry_credentials] :
    local.ghcr_registry_host => {
      auth = {
        username = credentials.username
        password = credentials.token
      }
    }
    if credentials != null
  }
}
