# This file defines global Cloudflare zones, vault mappings, site contracts, and host inventories shared across OpenTofu workspaces.

locals {
  tack_k3s_tunnel_names = {
    prod = "tack-k3s"
  }

  tack_domain_aliases = {
    "get-tack.com"    = "cfff9eaba9a95c6b6375be80bb88a31c"
    "tack.so"         = "ab327a658a8a5c849315a2833c6ae007"
    "tack.technology" = "6b20dd82026942a481429af4447d75f2"
  }

  shared_vars = {
    "proxmox_api_user"         = "ansible@pam"
    "proxmox_token_id"         = "ansible-token"
    "github_ssh_keys_user"     = "agoodkind"
    "login_dir"                = "/root"
    "guest_prep_revision"      = "1"
    "guest_prep_revision_file" = "/var/lib/configs/guest-prep-revision"
    "smtp_host"                = "mail.smtp2go.com"
    "smtp_port"                = "587"
    "smtp_from_domain"         = "goodkind.io"
  }

  root_domain = "goodkind.io"

  cloudflare_zones = {
    goodkind_io = {
      domain = local.root_domain
      id     = "13ccc5ba064b1661495c0ec86511e9a7"
    }
    silver_flare_com = {
      domain = "silver-flare.com"
      id     = "de02872854ceebbe1d731e3aef200de2"
    }
  }

  cloudflare_zone_ids = { for _, zone in local.cloudflare_zones : zone.domain => zone.id }

  cloudflare_account_id          = "ee7d7ca7d611ef8c2a07885e8362de0c"
  cloudflare_owner_email         = "alex@goodkind.io"
  proxmox_access_token_principal = "root@pam!opentofu-access"

  onepassword_vaults = jsondecode(file("${path.module}/onepassword-vaults.json"))
}

module "collingwood" {
  source      = "../../sites/collingwood"
  root_domain = local.root_domain
}

module "suburban" {
  source      = "../../sites/suburban"
  root_domain = local.root_domain
}

module "vp6670" {
  source = "../../hosts/vp6670"
}

output "hosts" {
  value = {
    vp6670 = module.vp6670
    p8z68  = module.p8z68
  }
}

output "sites" {
  value = {
    collingwood = module.collingwood
    suburban    = module.suburban
  }
}

output "shared_vars" { value = local.shared_vars }
output "proxmox_token_principal" { value = "${local.shared_vars.proxmox_api_user}!${local.shared_vars.proxmox_token_id}" }
output "proxmox_access_token_principal" { value = local.proxmox_access_token_principal }
output "cloudflare_zones" { value = local.cloudflare_zones }
output "cloudflare_zone_ids" { value = local.cloudflare_zone_ids }
output "tack_domain_aliases" { value = local.tack_domain_aliases }
output "tack_k3s_tunnel_names" { value = local.tack_k3s_tunnel_names }
output "root_domain" { value = local.root_domain }
output "cloudflare_account_id" { value = local.cloudflare_account_id }
output "cloudflare_owner_email" { value = local.cloudflare_owner_email }
output "onepassword_vaults" { value = local.onepassword_vaults }
