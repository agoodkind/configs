# This file defines node access network role that vp6670 uses for host networking.

resource "proxmox_virtual_environment_role" "access_network" {
  provider = proxmox.access

  role_id    = "ScopedAccessNetwork"
  privileges = ["Sys.AccessNetwork"]
}
