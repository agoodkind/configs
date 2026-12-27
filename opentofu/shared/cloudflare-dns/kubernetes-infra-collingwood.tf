# This file defines IPv6 DNS entries that shared/cloudflare-dns uses to publish Collingwood control-plane Kubernetes API servers under a host-independent hostname.

locals {
  infra_collingwood_k3s_prefix      = "k8s.infra"
  infra_collingwood_k3s_flat_prefix = "control-k8s"
  infra_collingwood_k3s_format      = "%s.%s"
  infra_collingwood_k3s_type        = "AAAA"
  infra_collingwood_k3s_ttl         = 1
  infra_collingwood_k3s_proxy       = false
  infra_collingwood_k3s_servers = {
    infra-k3s-1 = module.vp6670_infra.guests.infra-k3s-1
  }
}

resource "cloudflare_dns_record" "infra_collingwood_k3s" {
  provider = cloudflare.dns
  for_each = local.infra_collingwood_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.infra_collingwood_k3s_hostname
  type    = local.infra_collingwood_k3s_type
  content = each.value.address
  ttl     = local.infra_collingwood_k3s_ttl
  proxied = local.infra_collingwood_k3s_proxy
}

resource "cloudflare_dns_record" "infra_collingwood_k3s_flat" {
  provider = cloudflare.dns
  for_each = local.infra_collingwood_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.infra_collingwood_k3s_flat_hostname
  type    = local.infra_collingwood_k3s_type
  content = each.value.address
  ttl     = local.infra_collingwood_k3s_ttl
  proxied = local.infra_collingwood_k3s_proxy
}
