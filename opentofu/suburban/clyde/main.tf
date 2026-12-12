# This file defines Clyde container settings and GitHub SSH key lookup for suburban/clyde.

locals {
  guest_timezone       = "America/Los_Angeles"
  restricted_key_lines = []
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
