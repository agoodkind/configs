# This file wires shared contracts, host inventory, vault references, and derived tunnel settings that shared/cloudflare-zero-trust uses for tunnels and Zero Trust policies.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vp6670" {
  source = "../../hosts/vp6670/guests"
}

module "vp6670_infra" {
  source = "../../hosts/vp6670/infra-guests"
}

module "tack_contracts" {
  source = "../../modules/contracts/tack"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "vault_cloudflare_shared" {
  source = "../../modules/contracts/vaults/cloudflare_shared"
}

module "vault_proxmox_vp6670" {
  source = "../../modules/contracts/vaults/proxmox_vp6670"
}

locals {
  secrets_hostname   = module.secrets_contracts.hostname
  tack_static_routes = sort(concat(module.vp6670.guest_routes, module.vp6670_infra.guest_routes))

  tack_alias_ingress = [
    for hostname in keys(module.tack_contracts.domain_aliases) : {
      hostname       = hostname
      service        = local.tack_origin
      origin_request = { http_host_header = local.tack_home_hostname }
    }
  ]

  pveguest_nodes = {
    for connector in values(local.tack_connectors) : connector.guest.node => {
      endpoint  = connector.hypervisor.api_endpoint
      node_name = connector.hypervisor.node_name
      api_token = ephemeral.onepassword_item.proxmox_vp6670_api_token.password
      insecure  = local.proxmox_tls_insecure
    }
  }
}
