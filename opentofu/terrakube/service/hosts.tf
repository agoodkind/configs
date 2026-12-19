# This file defines temporary Proxmox connection constants used only while removed.tf forgets legacy VM 126 resources from terrakube/service state.

locals {
  proxmox_tls_insecure = true
  proxmox_token_format = "%s=%s"
}
