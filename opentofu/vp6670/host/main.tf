module "contracts" {
  source = "../../modules/contracts"
}

locals {
  shared_vars         = module.contracts.shared_vars
  cloudflare_zone_ids = module.contracts.cloudflare_zone_ids
}

resource "proxmox_acme_account" "host" {
  name      = local.acme_account
  contact   = var.cloudflare_owner_email
  directory = local.acme_directory
  tos       = local.acme_terms

  depends_on = [module.overlay]
}

resource "proxmox_acme_certificate" "host" {
  node_name = local.host.node.name
  account   = proxmox_acme_account.host.name

  domains = [
    {
      domain = local.host.identity.fqdn
      plugin = proxmox_acme_dns_plugin.host.plugin
    }
  ]
  depends_on = [module.overlay]
}

resource "proxmox_acme_dns_plugin" "host" {
  plugin = local.acme_plugin
  api    = "cf"

  data_wo = {
    CF_Account_ID = var.cloudflare_account_id
    CF_Zone_ID    = local.cloudflare_zone_ids["goodkind.io"]
    CF_Token      = var.vp6670_proxmox_acme_cloudflare_token
  }
  data_wo_version = local.acme_plugin_data_version

  depends_on = [module.overlay]
}

module "overlay" {
  source = "../../modules/overlay"

  ssh_host        = local.host.identity.fqdn
  node_name       = local.host.node.name
  commit          = "c6427c4f65394859840db51ce3a05fbbf8f9dd82"
  guest_api       = true
  automation_user = local.shared_vars.proxmox_api_user
  sriov           = true
  kernel_modules  = { allow = ["bonding"] }
  acme_account    = local.acme_account
  acme_plugin     = local.acme_plugin

  container_options = {
    retained_roles = ["PVEAdmin", "AnsibleCT", "ansible-minimal", "SysModify", "PVEVMAdmin", "ScopedAcmeCertificate"]
    hostnic = {
      vmids = [for guest in local.host.guest_networks : guest.vmid if guest.kind == "lxc"]
      links = flatten([for guest in local.host.guest_networks : [guest.ifname, guest.secondary_ifname] if guest.kind == "lxc"])
    }
    bpfdelegate = { vmids = [], cmds = [], maps = [], progs = [], attachs = [] }
  }
}

# Each ACME account and DNS plugin depends on module.overlay. The automation
# token of the provider needs the Sys.ACME roles that module.overlay grants.
#
# `tofu test` fails on an import block. Import an existing account with id
# "default", a plugin with id "cf", and a certificate with its node name
# through `./configsctl tofu import`.
locals {
  acme_directory = "https://acme-v02.api.letsencrypt.org/directory"
  acme_terms     = "https://letsencrypt.org/documents/LE-SA-v1.5-February-24-2025.pdf"
  acme_account   = "default"
  acme_plugin    = "cf"

  # OpenTofu sends data_wo to Proxmox again only when this number increases.
  # Increase it after a change of a Cloudflare DNS token.
  acme_plugin_data_version = 2
}

locals {
  proxmox_token_principal = module.contracts.proxmox_token_principal
  host                    = module.configuration.host
}

module "configuration" { source = "../../modules/vp6670/host/configuration" }
