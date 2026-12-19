# This file wires shared contracts, host inventory, vault references, and derived tunnel settings that shared/cloudflare-zero-trust uses for tunnels and Zero Trust policies.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vp6670" {
  source = "../../hosts/vp6670"
}

module "tack_contracts" {
  source = "../../modules/contracts/tack"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "onepassword_connect_contracts" {
  source      = "../../modules/contracts/onepassword-connect"
  root_domain = module.contracts.root_domain
}

module "vault_cloudflare_shared" {
  source = "../../modules/contracts/vaults/cloudflare_shared"
}

module "vault_proxmox_vp6670" {
  source = "../../modules/contracts/vaults/proxmox_vp6670"
}

locals {
  tack_alias_ingress = [
    for hostname in keys(module.tack_contracts.domain_aliases) : {
      hostname       = hostname
      service        = local.tack_origin
      origin_request = { http_host_header = local.tack_home_hostname }
    }
  ]

  connect_origin_url = format(local.connect_origin_url_format, local.connect_origin_host, local.connect_origin_port)
}
