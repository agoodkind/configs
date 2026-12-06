data "http" "github_ssh_keys" {
  url = "https://github.com/${module.contracts.shared_vars.github_ssh_keys_user}.keys"

  lifecycle {
    postcondition {
      condition     = self.status_code == 200 && length(trimspace(self.response_body)) > 0
      error_message = "GitHub returned an empty or failed SSH key response for ${module.contracts.shared_vars.github_ssh_keys_user}."
    }
  }
}

module "github_keys" {
  source        = "../modules/github-keys"
  response_body = data.http.github_ssh_keys.response_body
}

module "base" {
  source   = "../modules/base"
  for_each = local.guests

  node = local.vp6670.host.name
  vmid = each.value.vmid
  kind = each.value.kind
  name = each.key

  public_keys                  = each.value.kind == "lxc" ? module.github_keys.public_keys : []
  authorized_key_lines         = each.value.kind == "lxc" ? null : []
  restricted_key_lines         = []
  networkd_wait_online_enabled = each.value.kind == "lxc" ? false : null
  timezone                     = "America/Los_Angeles"
  login_dir                    = module.contracts.shared_vars.login_dir
  revision                     = module.contracts.shared_vars.guest_prep_revision
  revision_file                = module.contracts.shared_vars.guest_prep_revision_file

  mail_relay = {
    username         = "host-${replace(each.value.fqdn, ".", "-")}"
    host             = module.contracts.shared_vars.smtp_host
    port             = tonumber(module.contracts.shared_vars.smtp_port)
    from             = "${each.key}-mailer@${module.contracts.shared_vars.smtp_from_domain}"
    password_version = 1
  }

  scripts_updater_activation_run           = true
  scripts_updater_randomized_delay_seconds = 300

  depends_on = [pveguest_network_interface.eth0, module.vm]
}
