module "vault_network" { source = "../../modules/configuration/hosts/vault" }

module "guest_network" {
  source      = "../../modules/vault/guest-network"
  for_each    = { for key in ["seaweedfs"] : key => module.vault_network.guest_networks[key] }
  guest       = each.value
  dns_servers = module.vault_network.guest.dns_servers
}

import {
  for_each = { for key in ["seaweedfs"] : key => module.vault_network.guest_networks[key].vmid }
  to       = module.guest_network[each.key].pveguest_container_power.network[0]
  id       = "${module.vault_network.node.key}/${each.value}"
}
