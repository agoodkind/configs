# This file imports uplink bridge vmbr0 on Suburban hypervisor into OpenTofu state before removing its static Xfinity IPv4 address.

import {
  to = proxmox_network_linux_bridge.uplink
  id = "hypervisor:vmbr0"
}
