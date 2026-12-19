# This file wires shared contracts and host lookups that shared/cloudflare-dns uses to build Cloudflare DNS records.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vp6670" {
  source = "../../hosts/vp6670"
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

module "poweredge_hypervisor" {
  source = "../../modules/poweredge/services/poweredge_hypervisor"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "onepassword_connect_contracts" {
  source      = "../../modules/contracts/onepassword-connect"
  root_domain = module.contracts.root_domain
}

locals {
  poweredge_hypervisor  = module.poweredge_hypervisor.value
  cloudflare_zone_ids   = module.contracts.cloudflare_zone_ids
  connect_tunnel_target = "${data.cloudflare_zero_trust_tunnel_cloudflared.onepassword_connect.id}${local.connect_tunnel_domain_suffix}"
  connect_cert_hosts    = [module.contracts.cloudflare_zones.goodkind_io.domain, module.onepassword_connect_contracts.hostname]
}
