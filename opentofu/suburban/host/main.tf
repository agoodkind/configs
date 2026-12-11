module "contracts" {
  source = "../../modules/contracts"
}

locals {
  shared_vars = module.contracts.shared_vars
  service_mapping = {
    suburban_hypervisor = module.suburban_hypervisor.value
    vmbr1_suburban      = module.vmbr1_suburban.value
    vmbrtrunk_suburban  = { ipv4 = "10.240.4.5" }
  }
}

resource "proxmox_acme_account" "suburban" {
  provider  = proxmox.suburban
  name      = local.acme_account
  contact   = module.contracts.cloudflare_owner_email
  directory = local.acme_directory
  tos       = local.acme_terms

  depends_on = [module.overlay]
}

resource "proxmox_acme_certificate" "suburban" {
  provider  = proxmox.suburban
  node_name = "hypervisor"
  account   = proxmox_acme_account.suburban.name

  domains = [
    {
      domain = "hypervisor.suburban.goodkind.io"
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

module "suburban" {
  source = "../../modules/suburban/host"

  providers = { proxmox = proxmox.suburban }

  service_mapping = local.service_mapping
}

locals {

  overlay_hosts = { suburban = {
    ssh_host       = local.service_mapping.suburban_hypervisor.ipv6
    node_name      = "hypervisor"
    commit         = "9bd8a68b603a42cf2ef6901a8bc4c1b513c0bc19"
    guest_api      = true
    kernel_modules = null

    container_options = null

    grub_cmdline_linux_default = null
  } }
}

module "overlay" {
  source   = "../../modules/overlay"
  for_each = local.overlay_hosts

  ssh_host        = each.value.ssh_host
  ssh_private_key = data.onepassword_item.deployment_ssh_key.private_key_openssh
  node_name       = each.value.node_name
  commit          = each.value.commit
  guest_api       = each.value.guest_api
  automation_user = local.shared_vars.proxmox_api_user
  kernel_modules  = each.value.kernel_modules
  acme_account    = local.acme_account
  acme_plugin     = local.acme_plugin

  container_options = each.value.container_options

  grub_cmdline_linux_default = each.value.grub_cmdline_linux_default
}

# Each ACME account and DNS plugin depends on module.overlay. The automation
# token of the provider needs the Sys.ACME roles that module.overlay grants.
locals {
  acme_directory = "https://acme-v02.api.letsencrypt.org/directory"
  acme_terms     = "https://letsencrypt.org/documents/LE-SA-v1.5-February-24-2025.pdf"
  acme_account   = "default"
  acme_plugin    = "cf"

  # OpenTofu sends data_wo to Proxmox again only when this number increases.
  # Increase it after a change of a Cloudflare DNS token.
  acme_plugin_data_version = 2
}

locals { proxmox_token_principal = module.contracts.proxmox_token_principal }

module "suburban_hypervisor" {
  source = "../../modules/configuration/services/suburban_hypervisor"
}

module "vmbr1_suburban" {
  source = "../../modules/configuration/services/vmbr1_suburban"
}
