# This file defines ACME account, Cloudflare DNS plugin, and TLS certificate resources that xr11 uses for Proxmox API TLS.

locals {
  acme_account             = "default"
  acme_plugin              = "cf"
  acme_plugin_data_version = 2
}

resource "proxmox_acme_account" "host" {
  provider   = proxmox.acme
  name       = local.acme_account
  contact    = module.contracts.cloudflare_owner_email
  directory  = "https://acme-v02.api.letsencrypt.org/directory"
  tos        = "https://letsencrypt.org/documents/LE-SA-v1.5-February-24-2025.pdf"
  depends_on = [module.overlay]
}

resource "proxmox_acme_dns_plugin" "host" {
  provider = proxmox.acme
  plugin   = local.acme_plugin
  api      = "cf"

  data_wo = {
    CF_Account_ID = module.contracts.cloudflare_account_id
    CF_Zone_ID    = module.contracts.cloudflare_zones.goodkind_io.id
    CF_Token      = ephemeral.onepassword_item.acme_cloudflare_token.password
  }
  data_wo_version = local.acme_plugin_data_version

  depends_on = [module.overlay]
}

resource "proxmox_acme_certificate" "host" {
  provider  = proxmox.acme
  node_name = local.host.name
  account   = proxmox_acme_account.host.name

  domains = [{
    domain = local.host.management_fqdn
    plugin = proxmox_acme_dns_plugin.host.plugin
  }]

  depends_on = [module.overlay]
}
