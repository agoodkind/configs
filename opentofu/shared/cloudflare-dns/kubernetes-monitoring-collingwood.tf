# This file defines IPv6 DNS entries that shared/cloudflare-dns uses to publish Collingwood monitoring Kubernetes API and OpenTelemetry Collector endpoints under host-independent hostnames.

locals {
  monitoring_collingwood_k3s_flat_prefix  = "monitoring-k8s"
  monitoring_collingwood_otel_flat_prefix = "otel"
  monitoring_otel_infra_prefix            = "otel.infra"
  monitoring_collingwood_dns_format       = "%s.%s"
  monitoring_collingwood_dns_type         = "AAAA"
  monitoring_collingwood_dns_ttl          = 1
  monitoring_collingwood_dns_proxy        = false
}

resource "cloudflare_dns_record" "monitoring_collingwood_k3s_flat" {
  provider = cloudflare.dns
  for_each = local.monitoring_collingwood_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.monitoring_collingwood_k3s_flat_hostname
  type    = local.monitoring_collingwood_dns_type
  content = each.value.address
  ttl     = local.monitoring_collingwood_dns_ttl
  proxied = local.monitoring_collingwood_dns_proxy
}

resource "cloudflare_dns_record" "monitoring_collingwood_otel" {
  provider = cloudflare.dns
  for_each = local.monitoring_collingwood_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.monitoring_collingwood_otel_hostname
  type    = local.monitoring_collingwood_dns_type
  content = each.value.address
  ttl     = local.monitoring_collingwood_dns_ttl
  proxied = local.monitoring_collingwood_dns_proxy
}

resource "cloudflare_dns_record" "monitoring_otel_infra" {
  provider = cloudflare.dns
  for_each = local.monitoring_otel_infra_targets

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.monitoring_otel_infra_hostname
  type    = local.monitoring_collingwood_dns_type
  content = each.value.address
  ttl     = local.monitoring_collingwood_dns_ttl
  proxied = local.monitoring_collingwood_dns_proxy
}
