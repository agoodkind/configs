locals {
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
  guest_keys      = toset(keys(local.container_services))
  shared_vars     = local.shared_vars
  service_mapping = local.container_services
  timezone        = "America/Los_Angeles"
}

module "base" {
  source   = "../../modules/base"
  for_each = module.guest_inputs.guests

  node = each.value.node
  vmid = each.value.vmid
  kind = each.value.kind
  name = each.key

  authorized_key_lines        = each.value.authorized_key_lines
  extra_authorized_keys_files = each.value.extra_authorized_keys_files
  public_keys                 = each.value.authorized_key_lines == null ? module.github_keys.public_keys : []
  restricted_key_lines        = []
  mail_relay                  = try(module.guest_inputs.mail_relays[each.key], null)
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
  service_mapping = local.container_services
  vmnet           = module.suburban_config.vmnet
}
