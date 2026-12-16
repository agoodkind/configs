# This file imports existing Clyde container on Suburban hypervisor into suburban/host state during adoption from suburban/clyde.

import {
  to = proxmox_virtual_environment_container.guest["clyde"]
  id = module.inventory.lxc.clyde.import_id
}
