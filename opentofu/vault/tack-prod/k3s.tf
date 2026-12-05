# Provision Tack's Kubernetes servers through three rebuild phases.

variable "k3s_phase" {
  description = "Select absent, bootstrap VM 124, or run the three K3s servers."
  type        = string
  default     = "ready"

  validation {
    condition     = contains(["absent", "bootstrap", "ready"], var.k3s_phase)
    error_message = "Set k3s_phase to absent, bootstrap, or ready."
  }
}

variable "k3s_server_ca_hash" {
  description = "SHA-256 hash of the server CA from the new K3s cluster."
  type        = string
  default     = null

  validation {
    condition     = var.k3s_phase != "ready" || can(regex("^[0-9a-f]{64}$", var.k3s_server_ca_hash))
    error_message = "Set k3s_server_ca_hash from VM 124 before starting all three servers."
  }
}

locals {
  k3s_initial_server = "tack_k3s"
  k3s_servers = {
    for key, server in module.configuration.k3s_servers : key => server
    if var.k3s_phase == "ready" || (var.k3s_phase == "bootstrap" && key == local.k3s_initial_server)
  }
}

locals {
  k3s_deployment = {
    active_servers    = keys(local.k3s_servers)
    stopped_guest_ids = var.stopped_guest_ids
    bootstrap         = var.k3s_phase == "bootstrap"
    server_ca_hash    = var.k3s_server_ca_hash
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

module "k3s_vault" {
  source        = "../../modules/tack/proxmox-installation"
  providers     = { proxmox = proxmox, pveguest = pveguest }
  installation  = "vault"
  deployment    = local.k3s_deployment
  credentials   = local.k3s_credentials
  mapping_names = { vault = local.retained_pci_mapping_names }
}

locals {
  provisioned_servers = module.k3s_vault.servers
}

module "tack_application" {
  for_each             = local.k3s_servers
  source               = "../../modules/tack/application"
  guest                = local.provisioned_servers[each.key].guest
  identity             = module.configuration.application_identity
  application_replicas = module.configuration.application_replicas
  application_strategy = module.configuration.application_strategy
  application = {
    image         = "ghcr.io/agoodkind/tack-server@${local.tack_release.server_digest}"
    environment   = module.configuration.tack_k3s_application.environment
    ledger_hosts  = module.configuration.tack_k3s_application.ledger_hosts
    ledger_ca_pem = file("${path.module}/files/prod-ledger-ca.crt")
  }
  application_secret_versions = module.configuration.tack_k3s_application.secret_versions
  application_secrets = {
    database_url       = var.vault_tack_k3s_database_url
    audit_operator_dsn = var.vault_tack_k3s_audit_operator_dsn
    search_password    = var.vault_tack_search_password
    search_cursor_key  = var.vault_tack_search_cursor_key
    search_ca          = var.vault_tack_search_ca
    fdb_bootstrap      = var.vault_tack_k3s_fdb_bootstrap
  }
}

# Write each VM's Kubernetes Node manifest on its assigned peer.
resource "pveguest_file" "server_membership" {
  for_each = { for key, server in local.k3s_servers : key => server if var.k3s_phase == "ready" }
  node     = local.k3s_servers[each.value.peer].node
  vmid     = local.provisioned_servers[each.value.peer].vmid
  kind     = "qemu"
  path     = "/var/lib/rancher/k3s/server/manifests/member-${each.value.vmid}.yaml"
  content = templatefile("${path.module}/files/k3s-member.yaml.tftpl", {
    node_name = local.provisioned_servers[each.key].node_name
  })
}

output "tack_k3s" {
  description = "Production k3s VM identity, addresses, and nonsecret cluster configuration."
  value = var.k3s_phase == "absent" ? null : {
    vmid     = local.provisioned_servers[local.k3s_initial_server].vmid
    node     = module.configuration.tack_k3s.guest.node
    hostname = module.configuration.tack_k3s.guest.hostname
    ipv6     = module.configuration.tack_k3s.guest.ipv6
    cluster  = local.provisioned_servers[local.k3s_initial_server].cluster
  }
}
