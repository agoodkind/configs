resource "proxmox_acme_account" "poweredge" {
  provider  = proxmox.poweredge
  name      = local.acme_account
  contact   = module.contracts.cloudflare_owner_email
  directory = local.acme_directory
  tos       = local.acme_terms

  depends_on = [module.overlay]
}

resource "proxmox_acme_certificate" "poweredge" {
  provider  = proxmox.poweredge
  node_name = "poweredge"
  account   = proxmox_acme_account.poweredge.name

  domains = [
    {
      domain = local.host.hostname
      plugin = proxmox_acme_dns_plugin.poweredge.plugin
    }
  ]
  depends_on = [module.overlay]
}

resource "proxmox_acme_dns_plugin" "poweredge" {
  provider = proxmox.poweredge
  plugin   = local.acme_plugin
  api      = "cf"

  data_wo = {
    CF_Account_ID = module.contracts.cloudflare_account_id
    CF_Zone_ID    = module.contracts.cloudflare_zones.goodkind_io.id
    CF_Token      = ephemeral.onepassword_item.proxmox_xr11_acme_cloudflare_token.password
  }
  data_wo_version = local.acme_plugin_data_version

  depends_on = [module.overlay]
}

module "overlay" {
  source   = "../../modules/overlay"
  for_each = local.overlay_hosts

  ssh_host              = each.value.ssh_host
  ssh_private_key       = data.onepassword_item.deployment_ssh_key.private_key_openssh
  node_name             = each.value.node_name
  commit                = each.value.commit
  guest_api             = each.value.guest_api
  automation_user       = local.shared_vars.proxmox_api_user
  kernel_modules        = each.value.kernel_modules
  acme_account          = local.acme_account
  acme_plugin           = local.acme_plugin
  retain_node_acme_role = true

  container_options = each.value.container_options

  grub_cmdline_linux_default = each.value.grub_cmdline_linux_default
}
