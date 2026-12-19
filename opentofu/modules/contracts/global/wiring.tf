# This file derives Cloudflare zone lookup maps and exports global contract outputs for OpenTofu workspaces.

locals {
  cloudflare_zone_ids = { for _, zone in local.cloudflare_zones : zone.domain => zone.id }
}

output "shared_vars" {
  value = local.shared_vars
}

output "proxmox_token_principal" {
  value = local.proxmox_token_principal
}

output "proxmox_access_token_principal" {
  value = local.proxmox_access_token_principal
}

output "cloudflare_zones" {
  value = local.cloudflare_zones
}

output "cloudflare_zone_ids" {
  value = local.cloudflare_zone_ids
}

output "root_domain" {
  value = local.root_domain
}

output "cloudflare_account_id" {
  value = local.cloudflare_account_id
}

output "cloudflare_owner_email" {
  value = local.cloudflare_owner_email
}
