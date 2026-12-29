# This file defines IPv6 DNS records that shared/cloudflare-dns uses to route Collingwood and Suburban SeaweedFS S3 hostnames to storage Kubernetes nodes.

locals {
  seaweedfs_collingwood_prefix = "seaweedfs"
  seaweedfs_suburban_prefix    = "seaweedfs-qa"
  seaweedfs_dns_format         = "%s.%s"
  seaweedfs_dns_type           = "AAAA"
  seaweedfs_dns_ttl            = 1
  seaweedfs_dns_proxy          = false
  excluded_vp6670_guest_dns    = toset(["seaweedfs"])
  excluded_p8z68_guest_dns     = toset(["seaweedfs-qa"])
}

resource "cloudflare_dns_record" "seaweedfs_collingwood" {
  provider = cloudflare.dns
  for_each = local.seaweedfs_collingwood_nodes

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.seaweedfs_collingwood_hostname
  type    = local.seaweedfs_dns_type
  content = each.value.address
  ttl     = local.seaweedfs_dns_ttl
  proxied = local.seaweedfs_dns_proxy
}

resource "cloudflare_dns_record" "seaweedfs_suburban" {
  provider = cloudflare.dns
  for_each = local.seaweedfs_suburban_nodes

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.seaweedfs_suburban_hostname
  type    = local.seaweedfs_dns_type
  content = each.value.address
  ttl     = local.seaweedfs_dns_ttl
  proxied = local.seaweedfs_dns_proxy
}
