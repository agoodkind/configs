# This file defines mail settings, unattended upgrade settings, and Linux SSH provider configuration for Suburban hypervisor.

locals {
  unattended_upgrades_mail_to = "root"
  send_email_release_tag      = "202611160557-1d-9875b96"
  send_email_sha256           = "ed240a4dd5baae5cb493861d294a4eed18e973d86615c00d3c279a15440203b4"
  mail_local_recipient        = "alex@goodkind.io"
}

provider "linux" {
  ssh = {
    host        = module.inventory.host.management_ipv6
    host_key    = module.inventory.host.ssh_host_key
    agent       = false
    private_key = ephemeral.onepassword_item.deployment_ssh_key.private_key_openssh
  }
}
