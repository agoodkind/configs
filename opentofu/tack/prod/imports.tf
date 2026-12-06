import {
  for_each = local.containers
  to       = proxmox_virtual_environment_container.guest[each.key]
  id       = "${local.inventory.host.name}/${each.value.vmid}"
}

import {
  for_each = local.containers
  to       = pveguest_container_options.guest[each.key]
  id       = "${local.inventory.host.name}/${each.value.vmid}"
}
