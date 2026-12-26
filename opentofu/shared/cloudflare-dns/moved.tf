# This file defines one-time state moves that shared/cloudflare-dns uses to rename DNS record state for virtual machine 129 from onepassword-connect to infra-k3s-1.

moved {
  from = cloudflare_dns_record.vp6670_guest["onepassword-connect"]
  to   = cloudflare_dns_record.vp6670_guest["infra-k3s-1"]
}

moved {
  from = cloudflare_dns_record.infra_collingwood_k3s["onepassword-connect"]
  to   = cloudflare_dns_record.infra_collingwood_k3s["infra-k3s-1"]
}
