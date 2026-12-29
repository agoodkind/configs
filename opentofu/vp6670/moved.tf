# This file moves single-port vp6670 guest interface and SR-IOV resources into per-port map addresses.

moved {
  from = pveguest_host_network_interface.guest_port
  to   = pveguest_host_network_interface.guest_port["enp2s0f0np0"]
}

moved {
  from = pveguest_host_sriov.guests
  to   = pveguest_host_sriov.guests["enp2s0f0np0"]
}
