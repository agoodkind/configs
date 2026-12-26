# This file defines SR-IOV virtual function assignments that vp6670-infra attaches to infrastructure virtual machines.

resource "pveguest_host_sriov_vf" "guest" {
  provider  = pveguest.sriov
  for_each  = local.inventory.guests
  node      = local.host.name
  ifname    = local.host.guest_port
  vf        = each.value.vf
  mac       = each.value.mac
  driver    = each.value.vf_driver
  vf_ifname = each.value.vf_link
}
