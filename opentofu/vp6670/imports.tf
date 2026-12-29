# This file imports existing 10G guest port enp2s0f1np1 and its SR-IOV declaration on vp6670 into OpenTofu state.

import {
  to = pveguest_host_network_interface.guest_port["enp2s0f1np1"]
  id = "vp6670:enp2s0f1np1"
}

import {
  to = pveguest_host_sriov.guests["enp2s0f1np1"]
  id = "vp6670:enp2s0f1np1"
}
