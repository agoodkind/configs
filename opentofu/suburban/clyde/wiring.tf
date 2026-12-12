# This file wires shared modules that suburban/clyde uses to configure Clyde containers.

module "suburban_config" {
  source = "../../modules/configuration/hosts/suburban"
}

module "contracts" {
  source = "../../modules/contracts"
}

module "suburban_hypervisor" {
  source = "../../modules/configuration/services/suburban_hypervisor"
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
  timezone        = local.guest_timezone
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
  public_keys                 = module.github_keys.public_keys
  restricted_key_lines        = local.restricted_key_lines
  mail_relay                  = module.guest_inputs.mail_relays[each.key]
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

locals {
  shared_vars             = module.contracts.shared_vars
  suburban_hypervisor     = module.suburban_hypervisor.value
  proxmox_token_principal = module.contracts.proxmox_token_principal
}
