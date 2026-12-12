# This file defines contracts, PowerEdge host lookups, and locals that poweredge/host uses to configure PowerEdge hypervisor.

module "contracts" {
  source = "../../modules/contracts"
}

module "poweredge_hypervisor" {
  source = "../../modules/poweredge/services/poweredge_hypervisor"
}

locals {
  shared_vars = module.contracts.shared_vars
  host        = module.poweredge_hypervisor.value

  overlay_hosts = { poweredge = {
    ssh_host                   = local.host.ipv6
    node_name                  = "poweredge"
    commit                     = "9bd8a68b603a42cf2ef6901a8bc4c1b513c0bc19"
    guest_api                  = true
    kernel_modules             = null
    container_options          = null
    grub_cmdline_linux_default = "systemd.show_status=1"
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

  nodes = {
    poweredge = {
      endpoint  = "https://${local.host.ipv4}:8006"
      api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_xr11_api_token.password}"
      insecure  = true
    }
  }

  proxmox_token_principal = module.contracts.proxmox_token_principal
  cloudflared_files       = "${path.module}/../../modules/poweredge/cloudflared"
  send_email_release_tag  = "202611160557-1d-9875b96"
  send_email_sha256       = "ed240a4dd5baae5cb493861d294a4eed18e973d86615c00d3c279a15440203b4"
}
