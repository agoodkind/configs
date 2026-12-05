# Cloudflare publishes Terrakube's webhook hostname after its edge certificate becomes
# active.

module "configuration" { source = "../../modules/shared/terrakube-webhook-dns/configuration" }
module "contracts" { source = "../../modules/contracts" }

locals {
  zone_name = "goodkind.io"
  zone_id   = module.contracts.cloudflare_zone_ids[local.zone_name]
}

data "cloudflare_zero_trust_tunnel_cloudflared" "terrakube" {
  provider = cloudflare.tunnels

  account_id = var.cloudflare_account_id
  filter = {
    name       = module.configuration.tunnel_name
    is_deleted = false
  }

  lifecycle {
    postcondition {
      condition     = self.name == module.configuration.tunnel_name
      error_message = "Provision Terrakube's tunnel before publishing its webhook hostname."
    }
  }
}

resource "cloudflare_certificate_pack" "terrakube_webhook" {
  provider = cloudflare.certificates

  zone_id               = local.zone_id
  type                  = "advanced"
  hosts                 = [local.zone_name, module.configuration.webhook.hostname]
  certificate_authority = "lets_encrypt"
  validation_method     = "txt"
  validity_days         = 90
}

resource "cloudflare_dns_record" "terrakube_webhook" {
  provider = cloudflare.dns

  zone_id = local.zone_id
  name    = module.configuration.webhook.hostname
  type    = "CNAME"
  content = "${data.cloudflare_zero_trust_tunnel_cloudflared.terrakube.id}.cfargotunnel.com"
  ttl     = 1
  proxied = true

  lifecycle {
    precondition {
      condition     = cloudflare_certificate_pack.terrakube_webhook.status == "active"
      error_message = "Wait for Cloudflare to activate Terrakube's webhook certificate before publishing its hostname."
    }
  }
}
