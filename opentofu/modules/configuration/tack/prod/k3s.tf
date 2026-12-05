# Derive production Tack K3s settings from host inventory.

locals {
  k3s_inventory = {
    for guest in flatten([
      for node, host in local.k3s_hosts : [
        for key, network in host.guest_networks : {
          key     = key
          node    = node
          network = network
          role    = try(network.tack_k3s.role, null)
        } if startswith(key, "tack_k3s_") || can(network.tack_k3s)
      ]
    ]) : guest.key => guest
  }

  invalid_k3s_roles = [
    for key, guest in local.k3s_inventory : key
    if(!(guest.role == "server" && startswith(key, "tack_k3s_server_")) &&
    !(guest.role == "worker" && startswith(key, "tack_k3s_worker_")))
  ]

  k3s_guests = {
    for key, guest in local.k3s_inventory : key => {
      service_key       = key
      hostname          = "${replace(key, "_", "-")}.${local.k3s_hosts[guest.node].guest_domain}"
      node              = guest.node
      node_name         = local.k3s_hosts[guest.node].node_name
      vmid              = guest.network.vmid
      kind              = guest.network.kind
      mac_address       = guest.network.mac
      ipv6_cidr         = one(guest.network.addresses)
      ipv6              = one([for cidr in guest.network.addresses : split("/", cidr)[0]])
      dns_servers       = [for address in local.k3s_hosts[guest.node].guest.dns_servers : address if guest.role == "worker" || strcontains(address, ":")]
      datastore_id      = local.k3s_hosts[guest.node].guest.datastore_id
      image_datastore   = local.k3s_hosts[guest.node].guest.image_datastore
      snippet_datastore = local.k3s_hosts[guest.node].guest.snippet_datastore
      vf_index          = guest.network.index
      network           = guest.network
      role              = guest.role
      peer              = try(guest.network.tack_k3s.peer, null)
    }
  }

  k3s_servers = {
    for key, guest in local.k3s_guests : key => merge(guest, {
      join_url = guest.peer == null ? null : "https://[${local.k3s_guests[guest.peer].ipv6}]:6443"
    }) if guest.role == "server"
  }

  k3s_workers = {
    for key, guest in local.k3s_guests : key => guest if guest.role == "worker"
  }

  initial_k3s_server = one([for server in values(local.k3s_servers) : server if server.peer == null])
  tack_k3s = {
    guest       = local.initial_k3s_server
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
    worker_token_version                     = 2
    server_ca_hash                           = "73ae1f9542057e31c1725475a3db55652902c9745ff1eac53b1a358bad408d16"
    server_token_version                     = 2
    scripts_updater_activation_run           = true
    scripts_updater_randomized_delay_seconds = 300
  }
}

output "tack_k3s" {
  value = local.tack_k3s
}

output "k3s_servers" {
  value = local.k3s_servers

  precondition {
    condition     = length(local.invalid_k3s_roles) == 0
    error_message = "Set the Tack K3s role to match the server or worker key for ${join(", ", local.invalid_k3s_roles)}."
  }
}

output "k3s_workers" { value = local.k3s_workers }
