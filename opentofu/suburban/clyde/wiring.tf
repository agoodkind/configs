# This file defines contracts, hypervisor lookups, and guest inputs that suburban/clyde uses to configure Clyde containers.

module "suburban_config" {
  source = "../../modules/configuration/hosts/suburban"
}

module "contracts" {
  source = "../../modules/contracts"
}

module "suburban_hypervisor" {
  source = "../../modules/configuration/services/suburban_hypervisor"
}

data "http" "github_ssh_keys" {
  url = "https://github.com/${local.shared_vars.github_ssh_keys_user}.keys"
}

module "github_keys" {
  source        = "../../modules/github-keys"
  response_body = data.http.github_ssh_keys.response_body
}

module "guest_inputs" {
  source          = "../../modules/guest-inputs"
  guest_keys      = local.guest_keys
  shared_vars     = local.shared_vars
  service_mapping = local.container_services
  timezone        = "America/Los_Angeles"
}

locals {
  shared_vars         = module.contracts.shared_vars
  suburban_hypervisor = module.suburban_hypervisor.value
  container_services = {
    clyde_suburban = {
      hostname              = "clyde.suburban.goodkind.io"
      node                  = "suburban"
      vmid                  = 224
      ipv6                  = "3d06:bad:b01:210::224"
      mac_address           = "BC:24:11:04:02:24"
      mail_password_version = 2
    }
  }
  guest_keys              = toset(keys(local.container_services))
  guests                  = module.guest_inputs.guests
  mail_relays             = module.guest_inputs.mail_relays
  github_keys             = module.github_keys.public_keys
  proxmox_token_principal = module.contracts.proxmox_token_principal
  nodes = {
    (module.suburban_config.node.key) = {
      endpoint  = "https://[${local.suburban_hypervisor.ipv6}]:8006"
      api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
      insecure  = true
      node_name = module.suburban_config.node.name
    }
  }
}
