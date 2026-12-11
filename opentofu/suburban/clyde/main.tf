module "suburban_config" {
  source = "../../modules/configuration/hosts/suburban"
}

module "contracts" {
  source = "../../modules/contracts"
}

locals {
  shared_vars = module.contracts.shared_vars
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
  service_mapping = merge(local.container_services, {
    suburban_hypervisor = module.suburban_hypervisor.value
  })
  guest_keys = toset(["clyde_suburban"])
}

module "guest_inputs" {
  source          = "../../modules/guest-inputs"
  guest_keys      = local.guest_keys
  shared_vars     = local.shared_vars
  service_mapping = { for name in local.guest_keys : name => local.service_mapping[name] }
  timezone        = "America/Los_Angeles"
}

module "github_keys" {
  source        = "../../modules/github-keys"
  response_body = data.http.github_ssh_keys.response_body
}

locals {
  guests                  = module.guest_inputs.guests
  mail_relays             = module.guest_inputs.mail_relays
  github_keys             = module.github_keys.public_keys
  proxmox_token_principal = module.contracts.proxmox_token_principal
  nodes = {
    (module.suburban_config.node.key) = {
      endpoint  = "https://[${local.service_mapping.suburban_hypervisor.ipv6}]:8006"
      api_token = "${local.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_p8z68_v_lx_api_token.password}"
      insecure  = true
      node_name = module.suburban_config.node.name
    }
  }
}

module "base" {
  source   = "../../modules/base"
  for_each = local.guests

  node = each.value.node
  vmid = each.value.vmid
  kind = each.value.kind
  name = each.key

  authorized_key_lines        = each.value.authorized_key_lines
  extra_authorized_keys_files = each.value.extra_authorized_keys_files
  public_keys                 = each.value.authorized_key_lines == null ? local.github_keys : []
  restricted_key_lines        = []
  mail_relay                  = try(local.mail_relays[each.key], null)
  login_dir                   = local.shared_vars.login_dir
  revision                    = local.shared_vars.guest_prep_revision
  revision_file               = local.shared_vars.guest_prep_revision_file

  scripts_updater_activation_run           = each.value.scripts_updater_timer.activation_run
  scripts_updater_randomized_delay_seconds = each.value.scripts_updater_timer.randomized_delay_seconds
}

module "suburban" {
  source = "../../modules/suburban/clyde"

  providers = { proxmox = proxmox.suburban }

  ssh_keys        = trimspace(data.http.github_ssh_keys.response_body)
  service_mapping = local.service_mapping
  vmnet           = module.suburban_config.vmnet
}

data "http" "github_ssh_keys" {
  url = "https://github.com/${local.shared_vars.github_ssh_keys_user}.keys"
}

module "suburban_hypervisor" {
  source = "../../modules/configuration/services/suburban_hypervisor"
}
