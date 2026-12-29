# This file imports existing 25G guest ports on r640 into pveguest_host_network_interface resources.

import {
  to = pveguest_host_network_interface.guest_port["eno1np0"]
  id = "r640:eno1np0"
}

import {
  to = pveguest_host_network_interface.guest_port["eno2np1"]
  id = "r640:eno2np1"
}
