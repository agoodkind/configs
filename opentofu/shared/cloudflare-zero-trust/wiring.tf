# This file wires shared contracts, host inventory, vault references, and derived tunnel settings that shared/cloudflare-zero-trust uses for tunnels and Zero Trust policies.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vp6670" {
  source = "../../hosts/collingwood/vp6670/guests"
}

module "vp6670_infra" {
  source = "../../hosts/collingwood/vp6670/infra-guests"
}

module "tack_contracts" {
  source = "../../modules/contracts/tack"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  secrets_hostname                   = module.secrets_contracts.hostname
  secrets_api_domain                 = format(local.secrets_api_domain_format, local.secrets_hostname, local.secrets_api_path)
  secrets_kv_mount                   = module.secrets_contracts.kv_mount
  vault_role_id                      = trimspace(var.vault_role_id)
  vault_secret_id                    = trimspace(var.vault_secret_id)
  cloudflare_tunnel_routes_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_tunnel_routes_api_token.data.value))
  cloudflare_tunnel_api_token        = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_tunnel_api_token.data.value))
  cloudflare_zero_trust_api_token    = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_zero_trust_api_token.data.value))
  cloudflare_account_token_minter    = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_account_token_minter.data.value))
  proxmox_vp6670_api_token           = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_vp6670_api_token.data.value))
  tack_static_routes                 = sort(concat(module.vp6670.guest_routes, module.vp6670_infra.guest_routes))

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
      api_token = local.proxmox_vp6670_api_token
      insecure  = local.proxmox_tls_insecure
    }
  }
}
