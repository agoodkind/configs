# This file loads host and cluster contracts that kubernetes/tack-prod/collingwood uses to locate K3s server VMs, SeaweedFS snapshot storage, and cluster API metadata.

module "contracts" {
  source = "../../../modules/contracts"
}

module "cluster_contract" {
  source = "../../../modules/contracts/kubernetes/tack-prod/collingwood"

  vmnet_domain = module.contracts.sites.collingwood.networks.vmnet.domain
}

locals {
  inventory = module.contracts.hosts.vp6670
  host      = local.inventory.host
  seaweedfs = local.inventory.guests.seaweedfs
  k3s_servers = {
    tack-k3s-1 = local.inventory.guests.tack-k3s-1
    tack-k3s-2 = local.inventory.guests.tack-k3s-2
    tack-k3s-3 = local.inventory.guests.tack-k3s-3
  }
}
