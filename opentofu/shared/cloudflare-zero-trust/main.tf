module "contracts" {
  source = "../../modules/contracts"
}

locals {
  inventory               = yamldecode(file("${path.module}/../../inventory.yaml"))
  tack_static_route_label = "tack-tmp-statics"
  tack_static_routes = [
    for guest in concat(values(merge(values(local.inventory.containers)...)), values(merge(values(local.inventory.vms)...))) :
    "${split("/", guest.ipv6_cidr)[0]}/128"
  ]

  warp_include = concat([
    { address = "3eef::/48", description = "Suburban testbed IPv6" },
    { address = "3d06:bad:b01:200::/56", description = "Suburban IPv6" },
    { address = "10.240.0.0/16", description = "Suburban IPv4" },
    { address = "3d06:bad:b01:2600::/56", description = "Suburban NAT64" },
    { address = "3d06:bad:b01:6400::/56", description = "Production NAT64" },
    { address = "100.96.0.0/12", description = "WARP device addresses" },
    ], [
    for route in local.tack_static_routes : {
      address     = route
      description = local.tack_static_route_label
    }
  ], [{ host = "*.cloudflareaccess.com" }])

  berylax_beacon_sockaddr = "10.230.255.254:443"
  berylax_beacon_sha256   = "23a17d915ce0e1fa3eb5b1271c136c2bd3e00bd5d4d9cf079b60a99a956024fc"
}

module "cloudflare" {
  source = "../../modules/cloudflare"

  providers = {
    cloudflare         = cloudflare.zero_trust
    cloudflare.tunnels = cloudflare.tunnels
  }

  account_id  = module.contracts.cloudflare_account_id
  owner_email = module.contracts.cloudflare_owner_email

  berylax_beacon_sockaddr = local.berylax_beacon_sockaddr
  berylax_beacon_sha256   = local.berylax_beacon_sha256

  warp_include = local.warp_include
}

module "configuration" { source = "../../modules/shared/cloudflare-zero-trust/configuration" }
