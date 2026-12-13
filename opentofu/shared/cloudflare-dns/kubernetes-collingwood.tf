# This file defines multi-record IPv6 DNS entries that shared/cloudflare-dns uses to publish Collingwood Kubernetes API servers under a host-independent hostname.

locals {
  collingwood_k3s_hostname = "k8s.${module.contracts.sites.collingwood.networks.vmnet.domain}"
  collingwood_k3s_servers = {
    tack-k3s-1 = module.contracts.hosts.vp6670.guests.tack-k3s-1
    tack-k3s-2 = module.contracts.hosts.vp6670.guests.tack-k3s-2
    tack-k3s-3 = module.contracts.hosts.vp6670.guests.tack-k3s-3
  }
}

resource "cloudflare_dns_record" "collingwood_k3s" {
  provider = cloudflare.dns
  for_each = local.collingwood_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.collingwood_k3s_hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}
