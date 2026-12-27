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

module "vault_cloudflare_shared" {
  source = "../../modules/contracts/vaults/cloudflare_shared"
}

module "xr11_host" {
  source = "../../hosts/xr11/host"
}

module "r640_host" {
  source = "../../hosts/r640/host"
}

locals {
  cloudflare_zone_ids = module.contracts.cloudflare_zone_ids
  vp6670_guests       = merge(module.vp6670.guests, module.vp6670_infra.guests)
  infra_collingwood_k3s_hostname = format(
    local.infra_collingwood_k3s_format,
    local.infra_collingwood_k3s_prefix,
    module.collingwood.networks.vmnet.domain,
  )
  infra_collingwood_k3s_flat_hostname = format(
    local.infra_collingwood_k3s_format,
    local.infra_collingwood_k3s_flat_prefix,
    module.collingwood.networks.vmnet.domain,
  )
}
