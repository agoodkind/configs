# This file lets OpenTofu adopt existing XR11 Ethernet and DNS settings.

import {
  to = pveguest_host_network_interface.management
  id = local.host.management_interface_id
}

import {
  to = proxmox_virtual_environment_dns.host
  id = local.host.name
}
