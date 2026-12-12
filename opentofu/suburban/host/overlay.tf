# This file defines Proxmox overlay settings that suburban/host uses to configure host patches and roles.

locals {
  overlay_hosts = {
    suburban = {
      ssh_host    = local.suburban_hypervisor.ipv6
      remote_host = "[${local.suburban_hypervisor.ipv6}]"
      commit      = "9bd8a68b603a42cf2ef6901a8bc4c1b513c0bc19"
    }
  }
}
