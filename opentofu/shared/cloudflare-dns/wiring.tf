# This file wires shared contracts and host lookups that shared/cloudflare-dns uses to build Cloudflare DNS records.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vp6670" {
  source = "../../hosts/vp6670/guests"
}

module "vp6670_infra" {
  source = "../../hosts/vp6670/infra-guests"
}

module "vp6670_host" {
  source = "../../hosts/vp6670/host"
}

module "p8z68" {
  source = "../../hosts/p8z68"
}

module "collingwood" {
  source      = "../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "suburban" {
  source      = "../../sites/suburban"
  root_domain = module.contracts.root_domain
}

module "tack_contracts" {
  source = "../../modules/contracts/tack"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "xr11_host" {
  source = "../../hosts/xr11/host"
}

module "r640_host" {
  source = "../../hosts/r640/host"
}

module "r640" {
  source = "../../hosts/r640/guests"
}

locals {
  cloudflare_zone_ids               = module.contracts.cloudflare_zone_ids
  secrets_kv_mount                  = module.secrets_contracts.kv_mount
  vault_role_id                     = trimspace(var.vault_role_id)
  vault_secret_id                   = trimspace(var.vault_secret_id)
  cloudflare_api_token              = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_api_token.data.value))
  cloudflare_certificates_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_goodkind_io_certificates_api_token.data.value))
  cloudflare_silver_dns_api_token   = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_silver_flare_dns_api_token.data.value))
  cloudflare_tack_dns_api_token     = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_tack_dns_api_token.data.value))
  cloudflare_tunnel_api_token       = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_tunnel_api_token.data.value))
  vp6670_guests                     = merge(module.vp6670.guests, module.vp6670_infra.guests)
  infra_collingwood_k3s_flat_hostname = format(
    local.infra_collingwood_k3s_format,
    local.infra_collingwood_k3s_flat_prefix,
    module.collingwood.networks.vmnet.domain,
  )
}
