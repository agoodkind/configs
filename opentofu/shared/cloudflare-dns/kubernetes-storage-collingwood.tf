# This file defines multi-record IPv6 DNS entries that shared/cloudflare-dns uses to publish Collingwood storage Kubernetes API servers under a host-independent hostname.

locals {
  storage_collingwood_k3s_flat_prefix = "storage-k8s"
  storage_collingwood_k3s_format      = "%s.%s"
  storage_collingwood_k3s_type        = "AAAA"
  storage_collingwood_k3s_ttl         = 1
  storage_collingwood_k3s_proxy       = false
}

resource "cloudflare_dns_record" "storage_collingwood_k3s_flat" {
  provider = cloudflare.dns
  for_each = local.storage_collingwood_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.storage_collingwood_k3s_flat_hostname
  type    = local.storage_collingwood_k3s_type
  content = each.value.address
  ttl     = local.storage_collingwood_k3s_ttl
  proxied = local.storage_collingwood_k3s_proxy
}
