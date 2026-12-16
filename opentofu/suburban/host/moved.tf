# This file moves Suburban management bridge state address from retired module.suburban into root host networking.

moved {
  from = module.suburban.proxmox_network_linux_bridge.vm_management_suburban
  to   = proxmox_network_linux_bridge.management
}
