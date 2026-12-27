# This file defines multi-record IPv6 DNS entries that shared/cloudflare-dns uses to publish Suburban QA Tack Kubernetes API servers.

locals {
  tack_qa_suburban_k3s_hostname      = "k8s.qa.tack.${module.suburban.networks.vmnet.domain}"
  tack_qa_suburban_k3s_flat_hostname = "tack-qa-k8s.${module.suburban.networks.vmnet.domain}"
  tack_qa_suburban_k3s_servers = {
    tack-qa-k3s-1 = module.p8z68.guests.tack-qa-k3s-1
    tack-qa-k3s-2 = module.p8z68.guests.tack-qa-k3s-2
    tack-qa-k3s-3 = module.p8z68.guests.tack-qa-k3s-3
  }
}

resource "cloudflare_dns_record" "tack_qa_suburban_k3s" {
  provider = cloudflare.dns
  for_each = local.tack_qa_suburban_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.tack_qa_suburban_k3s_hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "tack_qa_suburban_k3s_flat" {
  provider = cloudflare.dns
  for_each = local.tack_qa_suburban_k3s_servers

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  name    = local.tack_qa_suburban_k3s_flat_hostname
  type    = "AAAA"
  content = each.value.address
  ttl     = 1
  proxied = false
}
