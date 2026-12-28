# This file defines an Advanced Certificate Pack that Cloudflare uses to serve per-host SSO consoles and infrastructure endpoints under *.infra.goodkind.io over HTTPS.

locals {
  infra_wildcard_hostname = "*.infra.${module.contracts.cloudflare_zones.goodkind_io.domain}"
  infra_cert_type         = "advanced"
  infra_cert_authority    = "lets_encrypt"
  infra_cert_validation   = "txt"
  infra_cert_validity     = 90
}

resource "cloudflare_certificate_pack" "infra_wildcard" {
  provider = cloudflare.certificates

  zone_id               = module.contracts.cloudflare_zones.goodkind_io.id
  type                  = local.infra_cert_type
  hosts                 = [module.contracts.cloudflare_zones.goodkind_io.domain, local.infra_wildcard_hostname]
  certificate_authority = local.infra_cert_authority
  validation_method     = local.infra_cert_validation
  validity_days         = local.infra_cert_validity
}
