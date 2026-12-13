# This file defines a one-time state move that shared/cloudflare-dns uses to rename collingwood_k3s DNS records to tack_prod_collingwood_k3s in place.

moved {
  from = cloudflare_dns_record.collingwood_k3s
  to   = cloudflare_dns_record.tack_prod_collingwood_k3s
}
