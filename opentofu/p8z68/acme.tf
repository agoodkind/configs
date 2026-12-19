# This file defines ACME account, DNS plugin, and certificate resources that p8z68 uses to manage TLS certificates.

locals {
  acme_account = "default"
  acme_plugin  = "cf"

  # OpenTofu sends data_wo to Proxmox again only when this number increases.
  # Increase it after a change of a Cloudflare DNS token.
  acme_plugin_data_version = 2
}

# Each ACME account and DNS plugin depends on module.overlay. The automation
# token of the provider needs the Sys.ACME roles that module.overlay grants.
resource "proxmox_acme_account" "suburban" {
  provider  = proxmox.suburban
  name      = local.acme_account
  contact   = module.contracts.cloudflare_owner_email
  directory = "https://acme-v02.api.letsencrypt.org/directory"
  tos       = "https://letsencrypt.org/documents/LE-SA-v1.5-February-24-2025.pdf"

  depends_on = [module.overlay]
}

resource "proxmox_acme_certificate" "host" {
  provider  = proxmox.suburban
  node_name = module.inventory.host.proxmox_node
  account   = proxmox_acme_account.suburban.name
  force     = true

  domains = [
    {
      domain = module.inventory.host.management_fqdn
      plugin = proxmox_acme_dns_plugin.suburban.plugin
    }
  ]
  depends_on = [module.overlay]
}

resource "proxmox_acme_dns_plugin" "suburban" {
  provider = proxmox.suburban
  plugin   = local.acme_plugin
  api      = "cf"

  data_wo = {
    CF_Account_ID = module.contracts.cloudflare_account_id
    CF_Zone_ID    = module.contracts.cloudflare_zones.goodkind_io.id
    CF_Token      = ephemeral.onepassword_item.proxmox_p8z68_v_lx_acme_cloudflare_token.password
  }
  data_wo_version = local.acme_plugin_data_version

  depends_on = [module.overlay]
}
