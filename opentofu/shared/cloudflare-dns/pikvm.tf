# This file defines an edge certificate that Cloudflare uses to serve suburban PiKVM web console over HTTPS.

locals {
  pikvm_hostname = "pikvm.management.suburban.${module.contracts.cloudflare_zones.goodkind_io.domain}"
}

resource "cloudflare_certificate_pack" "pikvm" {
  provider = cloudflare.certificates

  zone_id               = module.contracts.cloudflare_zones.goodkind_io.id
  type                  = "advanced"
  hosts                 = [module.contracts.cloudflare_zones.goodkind_io.domain, local.pikvm_hostname]
  certificate_authority = "lets_encrypt"
  validation_method     = "txt"
  validity_days         = 90
}
