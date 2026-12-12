# This file defines Proxmox overlay and GRUB settings that poweredge/host uses to configure host patches, roles, and boot messages.

locals {
  overlay_hosts = {
    poweredge = {
      ssh_host                   = local.host.ipv6
      remote_host                = "[${local.host.ipv6}]"
      commit                     = "9bd8a68b603a42cf2ef6901a8bc4c1b513c0bc19"
      grub_cmdline_linux_default = "systemd.show_status=1"
    }
  }
}
