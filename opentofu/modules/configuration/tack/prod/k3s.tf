locals {
  worker_hostnames = {
    tack_k3s_worker_1 = "tack-k3s-worker-1.${module.vp6670_host.identity.guest_domain}"
  }
  k3s_workers = { for key, hostname in local.worker_hostnames : key => merge(module.vp6670_host.guest, {
    hostname    = hostname
    node        = module.vp6670_host.node.key
    vmid        = module.vp6670_host.guest_networks[key].vmid
    service_key = key
    mac_address = module.vp6670_host.guest_networks[key].mac
  }) }
  tack_k3s_guest = {
    hostname    = "tack-k3s.${module.vp6670_host.identity.guest_domain}"
    service_key = "tack_k3s"
    node        = module.vp6670_host.node.key
    vmid        = module.vp6670_host.guest_networks.tack_k3s.vmid
    kind        = "qemu"
    ipv6        = "3d06:bad:b01::124"
    mac_address = module.vp6670_host.guest_networks.tack_k3s.mac
  }
  tack_k3s = {
    guest = merge(local.tack_k3s_guest, module.vp6670_host.guest, {
      ipv6_cidr = "${local.tack_k3s_guest.ipv6}/64"
    })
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
    server_token_version                     = 1
    worker_token_version                     = 2
    server_ca_hash                           = "73ae1f9542057e31c1725475a3db55652902c9745ff1eac53b1a358bad408d16"
    scripts_updater_activation_run           = true
    scripts_updater_randomized_delay_seconds = 300
  }
}

output "tack_k3s" {
  value = local.tack_k3s
}

output "k3s_workers" { value = local.k3s_workers }
