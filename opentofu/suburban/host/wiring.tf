# This file defines contracts, hypervisor lookups, and locals that suburban/host uses to configure Suburban hypervisor.

module "contracts" {
  source = "../../modules/contracts"
}

module "suburban_config" {
  source = "../../modules/configuration/hosts/suburban"
}

module "suburban_hypervisor" {
  source = "../../modules/configuration/services/suburban_hypervisor"
}

module "vmbr1_suburban" {
  source = "../../modules/configuration/services/vmbr1_suburban"
}

locals {
  shared_vars = module.contracts.shared_vars
  service_mapping = {
    suburban_hypervisor = module.suburban_hypervisor.value
    vmbr1_suburban      = module.vmbr1_suburban.value
    vmbrtrunk_suburban  = { ipv4 = "10.240.4.5" }
  }
  overlay_hosts = { suburban = {
    ssh_host       = local.service_mapping.suburban_hypervisor.ipv6
    node_name      = "hypervisor"
    commit         = "9bd8a68b603a42cf2ef6901a8bc4c1b513c0bc19"
    guest_api      = true
    kernel_modules = null

    container_options = null

    grub_cmdline_linux_default = null
  } }

  # Each ACME account and DNS plugin depends on module.overlay. The automation
  # token of the provider needs the Sys.ACME roles that module.overlay grants.
  acme_directory = "https://acme-v02.api.letsencrypt.org/directory"
  acme_terms     = "https://letsencrypt.org/documents/LE-SA-v1.5-February-24-2025.pdf"
  acme_account   = "default"
  acme_plugin    = "cf"

  # OpenTofu sends data_wo to Proxmox again only when this number increases.
  # Increase it after a change of a Cloudflare DNS token.
  acme_plugin_data_version = 2

  proxmox_token_principal = module.contracts.proxmox_token_principal
}
