module "base" {
  source   = "../modules/base"
  for_each = module.vp6670.guests

  node = module.vp6670.host.name
  vmid = each.value.vmid
  kind = each.value.kind
  name = each.key

  public_keys                  = []
  authorized_key_lines         = []
  restricted_key_lines         = []
  networkd_wait_online_enabled = each.value.kind == "lxc" ? false : null
  timezone                     = "America/Los_Angeles"
  login_dir                    = module.contracts.shared_vars.login_dir
  revision                     = module.contracts.shared_vars.guest_prep_revision
  revision_file                = module.contracts.shared_vars.guest_prep_revision_file

  mail_relay = {
    username         = "host-${replace(each.value.hostname, ".", "-")}"
    host             = module.contracts.shared_vars.smtp_host
    port             = tonumber(module.contracts.shared_vars.smtp_port)
    from             = "${each.key}-mailer@${module.contracts.shared_vars.smtp_from_domain}"
    password_version = 1
  }

  scripts_updater_activation_run           = true
  scripts_updater_randomized_delay_seconds = 300

  depends_on = [pveguest_network_interface.eth0, module.vm]
}
