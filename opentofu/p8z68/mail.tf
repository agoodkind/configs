# This file defines mail settings, unattended upgrade settings, and Linux SSH provider configuration for Suburban hypervisor.

locals {
  unattended_upgrades_mail_to = "root"
  mail_local_recipient        = "alex@goodkind.io"
  automation_ssh_port         = 2222
}

provider "linux" {
  ssh = {
    host        = module.inventory.host.management_ipv6
    port        = local.automation_ssh_port
    host_key    = module.inventory.host.ssh_host_key
    agent       = false
    private_key = local.deployment_ssh_key
  }
}

provider "goodkind-linux" {
  ssh = {
    host        = module.inventory.host.management_ipv6
    port        = local.automation_ssh_port
    host_key    = module.inventory.host.ssh_host_key
    agent       = false
    private_key = local.deployment_ssh_key
  }
}
