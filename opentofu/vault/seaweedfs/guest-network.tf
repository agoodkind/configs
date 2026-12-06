module "vault_network" { source = "../../modules/configuration/hosts/vault" }

module "guest_network" {
  source      = "../../modules/vault/guest-network"
  for_each    = { for key in ["seaweedfs"] : key => module.vault_network.guest_networks[key] }
  guest       = each.value
  dns_servers = module.vault_network.guest.dns_servers
}
