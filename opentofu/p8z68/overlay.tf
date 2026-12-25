# This file defines Proxmox overlay settings that p8z68 uses to configure host patches and roles.

locals {
  remote_file_auth = {
    private_key_env_var = "DEPLOYMENT_SSH_PRIVATE_KEY"
  }

  overlay_hosts = {
    (module.inventory.host.name) = {
      ssh_host    = module.inventory.host.management_ipv6
      remote_host = "[${module.inventory.host.management_ipv6}]"
    }
  }
}
