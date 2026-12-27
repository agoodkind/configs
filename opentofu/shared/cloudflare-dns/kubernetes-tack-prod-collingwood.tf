# This file defines multi-record IPv6 DNS entries that shared/cloudflare-dns uses to publish Collingwood production Tack Kubernetes API servers under a host-independent hostname.

locals {
  tack_prod_collingwood_k3s_hostname      = "k8s.tack-prod.${module.collingwood.networks.vmnet.domain}"
  tack_prod_collingwood_k3s_flat_hostname = "tack-prod-k8s.${module.collingwood.networks.vmnet.domain}"
  tack_prod_collingwood_k3s_servers = {
    tack-k3s-1 = module.vp6670.guests.tack-k3s-1
    tack-k3s-2 = module.vp6670.guests.tack-k3s-2
    tack-k3s-3 = module.vp6670.guests.tack-k3s-3
  }
}

resource "cloudflare_dns_record" "tack_prod_collingwood_k3s" {
  provider = cloudflare.dns
  for_each = local.tack_prod_collingwood_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.tack_prod_collingwood_k3s_hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "tack_prod_collingwood_k3s_flat" {
  provider = cloudflare.dns
  for_each = local.tack_prod_collingwood_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.tack_prod_collingwood_k3s_flat_hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}
