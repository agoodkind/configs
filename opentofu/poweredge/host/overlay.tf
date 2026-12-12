# This file defines Proxmox overlay settings that poweredge/host uses to configure host patches and roles.

locals {
  overlay_hosts = {
    poweredge = {
      ssh_host                   = local.host.ipv6
      node_name                  = "poweredge"
      commit                     = "9bd8a68b603a42cf2ef6901a8bc4c1b513c0bc19"
      guest_api                  = true
      kernel_modules             = null
      container_options          = null
      grub_cmdline_linux_default = "systemd.show_status=1"
      retain_node_acme_role      = true
    }
  }
}
