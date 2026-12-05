# Provision production Tack Kubernetes servers.

locals {
  k3s_initial_server = module.configuration.tack_k3s.guest.service_key
}

locals {
  k3s_deployment = {
    stopped_guest_ids = var.stopped_guest_ids
    server_ca_hash    = null
  }
  k3s_credentials = {
    server_token = var.vault_tack_k3s_server_token
    registry = {
      username = module.configuration.vm_recipe.registry_username
      token    = var.vault_tack_ghcr_pull_token
    }
    snapshot = {
      access_key = trimspace(var.vault_seaweedfs_s3_access_key)
      secret_key = trimspace(var.vault_seaweedfs_s3_secret_key)
    }
  }
}

module "k3s_vp6670" {
  source       = "../../modules/tack/proxmox-installation"
  providers    = { proxmox = proxmox, pveguest = pveguest }
  installation = "vp6670"
  deployment   = local.k3s_deployment
  credentials  = local.k3s_credentials
}

locals {
  provisioned_servers = module.k3s_vp6670.servers
}

output "tack_k3s" {
  description = "Production k3s VM identity, addresses, and nonsecret cluster configuration."
  value = {
    vmid     = local.provisioned_servers[local.k3s_initial_server].vmid
    node     = module.configuration.tack_k3s.guest.node
    hostname = module.configuration.tack_k3s.guest.hostname
    ipv6     = module.configuration.tack_k3s.guest.ipv6
    cluster  = local.provisioned_servers[local.k3s_initial_server].cluster
  }
}
