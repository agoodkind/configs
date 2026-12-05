locals {
  tack_k3s_worker_identity = {
    hostname    = "tack-k3s-worker-1.suburban.goodkind.io"
    service_key = "tack_k3s_worker_1_suburban"
    node        = module.suburban_host.node.key
    vmid        = 229
    kind        = "qemu"
    ipv4        = cidrhost(module.suburban_host.vmnet.ipv4_cidr, 11)
    ipv6        = "3d06:bad:b01:210::229"
    mac_address = "BC:24:11:04:02:29"
  }
  tack_k3s_worker = {
    guest = merge(local.tack_k3s.guest, local.tack_k3s_worker_identity, {
      ipv4_cidr = "${local.tack_k3s_worker_identity.ipv4}/${split("/", module.suburban_host.vmnet.ipv4_cidr)[1]}"
      ipv6_cidr = "${local.tack_k3s_worker_identity.ipv6}/64"
    })
    capacity = { cores = 4, memory_mib = 8192, disk_gib = 40 }
    node_labels = {
      "topology.kubernetes.io/region" = module.suburban_host.node.key
      "topology.kubernetes.io/zone"   = module.suburban_host.node.name
    }
    bootstrap_token_version = 1
  }
}

output "tack_k3s_worker" { value = local.tack_k3s_worker }
