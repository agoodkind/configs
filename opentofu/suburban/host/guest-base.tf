# This file applies base guest configuration that suburban/host uses to prepare Suburban QA containers and virtual machines.

module "base" {
  source   = "../../modules/base"
  for_each = local.managed_guests

  node = each.value.node
  vmid = each.value.vmid
  kind = each.value.kind
  name = each.key

  public_keys                  = []
  authorized_key_lines         = []
  restricted_key_lines         = []
  networkd_wait_online_enabled = each.value.kind == "lxc" ? false : null
  timezone                     = local.guest_timezone
  login_dir                    = local.shared_vars.login_dir
  revision                     = local.shared_vars.guest_prep_revision
  revision_file                = local.shared_vars.guest_prep_revision_file

  mail_relay = {
    username         = each.value.mail_username
    host             = local.shared_vars.smtp_host
    port             = tonumber(local.shared_vars.smtp_port)
    from             = each.value.mail_from
    password_version = local.mail_relay_password_version
  }

  scripts_updater_activation_run           = true
  scripts_updater_randomized_delay_seconds = local.scripts_updater_randomized_delay_seconds

  depends_on = [proxmox_virtual_environment_container.guest, module.vm]
}
