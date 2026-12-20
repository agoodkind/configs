# This file imports active and retiring virtual function assignments on vp6670 into OpenTofu state.

import {
  for_each = local.inventory.guests
  to       = pveguest_host_sriov_vf.guest[each.key]
  id       = "${local.host.name}/${local.host.guest_port}/${each.value.vf}"
}

import {
  to = pveguest_host_sriov_vf.retired_terrakube
  id = "${local.host.name}/${local.host.guest_port}/${local.retired_terrakube_vf}"
}
