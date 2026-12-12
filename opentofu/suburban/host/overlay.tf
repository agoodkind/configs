# This file defines Proxmox overlay settings that suburban/host uses to configure host patches and roles.

locals {
  overlay_hosts = {
    suburban = {
      ssh_host                   = local.suburban_hypervisor.ipv6
      node_name                  = "hypervisor"
      commit                     = "9bd8a68b603a42cf2ef6901a8bc4c1b513c0bc19"
      guest_api                  = true
      kernel_modules             = null
      container_options          = null
      grub_cmdline_linux_default = null
    }
  }
}
