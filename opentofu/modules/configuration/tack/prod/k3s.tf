# Define Tack server identities, peer addresses, and K3s settings.

locals {
  server_placements = {
    tack_k3s   = { host = "vault", peer = "tack_k3s_2" }
    tack_k3s_2 = { host = "vault", peer = "tack_k3s_3" }
    tack_k3s_3 = { host = "vault", peer = "tack_k3s" }
  }

  server_networks = { for key, placement in local.server_placements : key => local.k3s_hosts[placement.host].guest_networks[key] }
  k3s_servers = { for key, placement in local.server_placements : key => merge(local.k3s_hosts[placement.host].guest, {
    service_key = key
    hostname    = "${replace(key, "_", "-")}.${placement.host}.goodkind.io"
    node        = placement.host
    node_name   = local.k3s_hosts[placement.host].node_name
    vmid        = local.server_networks[key].vmid
    kind        = "qemu"
    mac_address = local.server_networks[key].mac
    ipv6_cidr   = one(local.server_networks[key].addresses)
    ipv6        = split("/", one(local.server_networks[key].addresses))[0]
    peer        = placement.peer
  }) }

  tack_k3s_guest = local.k3s_servers.tack_k3s
  tack_k3s = {
    guest       = local.tack_k3s_guest
    cloud_image = module.artifacts.debian_generic_image
    artifact    = module.artifacts.k3s
    cluster_network = {
      pod_cidr     = "fd42:7461:636b:300::/56"
      service_cidr = "fd42:7461:636b:400::/112"
      dns_address  = "fd42:7461:636b:400::a"
    }
    snapshot = {
      endpoint = "[${module.seaweedfs.value.ipv6}]:8333"
      bucket   = "tack-backups"
      folder   = "k3s/prod"
      region   = "us-east-1"
      insecure = true
    }
    snapshot_credentials_version             = 1
    server_token_version                     = 2
    scripts_updater_activation_run           = true
    scripts_updater_randomized_delay_seconds = 300
  }
}

output "tack_k3s" {
  value = local.tack_k3s
}

output "k3s_servers" { value = local.k3s_servers }
output "server_networks" { value = local.server_networks }
