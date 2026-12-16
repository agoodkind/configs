# This file imports existing Clyde container on Suburban hypervisor into suburban/host state during adoption from suburban/clyde.

locals {
  imported_lxc = {
    clyde = module.inventory.lxc.clyde.import_id
  }
}

import {
  for_each = local.imported_lxc
  to       = proxmox_virtual_environment_container.guest[each.key]
  id       = each.value
}
