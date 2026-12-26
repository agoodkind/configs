# This file defines one-time state imports that shared/cloudflare-dns uses to adopt existing suburban PiKVM DNS record and edge certificate.

import {
  to = cloudflare_dns_record.static["goodkind.io/CNAME/pikvm.infra.suburban.goodkind.io/9bb7f4c3"]
  id = "13ccc5ba064b1661495c0ec86511e9a7/9bb7f4c3167b16241f6832dad707e73d"
}

import {
  to = cloudflare_certificate_pack.pikvm
  id = "13ccc5ba064b1661495c0ec86511e9a7/abf37e95-5fc5-4a77-a06d-f1497c62c889"
}
