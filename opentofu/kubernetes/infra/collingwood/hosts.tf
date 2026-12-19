# This file defines Proxmox connection constants that kubernetes/infra/collingwood uses when wiring host endpoints.

locals {
  proxmox_tls_insecure = true
  proxmox_token_format = "%s=%s"
}
