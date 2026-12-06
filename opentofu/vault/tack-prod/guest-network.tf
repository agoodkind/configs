module "vault_network" { source = "../../modules/configuration/hosts/vault" }

module "guest_network" {
  source               = "../../modules/vault/guest-network"
  for_each             = { for key in concat(tolist(module.configuration.guest_keys), ["tack_k3s"]) : key => module.vault_network.guest_networks[key] }
  guest                = each.value
  dns_servers          = module.vault_network.guest.dns_servers
  ipv6_proxy_neighbors = each.key == "tack" ? [local.k3s_kafka_address, local.audit_consumer_address] : null
}
