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

module "k3s_host" {
  for_each = {
    for key, host in module.configuration.k3s_hosts : key => host
    if contains([for server in module.configuration.k3s_servers : server.node], key)
  }
  source    = "../../modules/platform/k3s-host"
  providers = { proxmox = proxmox.hosts[each.key] }

  host = {
    key             = each.key
    node_name       = each.value.node_name
    image_datastore = each.value.guest.image_datastore
  }
  cloud_image     = module.configuration.tack_k3s.cloud_image
  sriov_interface = each.value.sriov == null ? null : each.value.sriov.primary
  guests = {
    for key, server in module.configuration.k3s_servers : key => {
      vf_index = try(module.configuration.server_networks[key].index, null)
    } if server.node == each.key
  }
  mapping_names = {
    for key, name in local.retained_pci_mapping_names : key => name
    if each.key == "vault"
  }
}

module "tack_server" {
  for_each  = local.k3s_servers
  source    = "../../modules/platform/k3s-server"
  providers = { proxmox = proxmox.hosts[each.value.node] }

  guest          = each.value
  cloud_image_id = module.k3s_host[each.value.node].cloud_image_id
  vm_capacity    = module.configuration.vm_capacity
  recipe         = module.configuration.vm_recipe
  pci_mapping    = lookup(module.k3s_host[each.value.node].pci_mappings, each.key, null)
  base = {
    login_dir                                = local.shared_vars.login_dir
    revision                                 = local.shared_vars.guest_prep_revision
    revision_file                            = local.shared_vars.guest_prep_revision_file
    scripts_updater_activation_run           = module.configuration.tack_k3s.scripts_updater_activation_run
    scripts_updater_randomized_delay_seconds = module.configuration.tack_k3s.scripts_updater_randomized_delay_seconds
  }
  k3s_artifact                 = module.configuration.tack_k3s.artifact
  cluster_network              = module.configuration.tack_k3s.cluster_network
  snapshot                     = module.configuration.tack_k3s.snapshot
  snapshots_enabled            = module.configuration.snapshots_enabled
  snapshot_credentials_version = module.configuration.tack_k3s.snapshot_credentials_version
  server_token_version         = module.configuration.tack_k3s.server_token_version
  registry_credentials_version = module.configuration.tack_k3s_application.registry_credentials_version
  started                      = !contains(var.stopped_guest_ids, each.value.vmid)
  bootstrap                    = var.k3s_phase == "bootstrap"
  join_url                     = "https://[${module.configuration.k3s_servers[each.value.peer].ipv6}]:6443"
  server_ca_hash               = var.k3s_server_ca_hash
  server_token                 = var.vault_tack_k3s_server_token
  registry_credentials = {
    username = module.configuration.vm_recipe.registry_username
    token    = var.vault_tack_ghcr_pull_token
  }
  snapshot_credentials = {
    access_key = trimspace(var.vault_seaweedfs_s3_access_key)
    secret_key = trimspace(var.vault_seaweedfs_s3_secret_key)
  }
}

module "tack_application" {
  for_each             = local.k3s_servers
  source               = "../../modules/tack/application"
  guest                = module.tack_server[each.key].guest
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
  vmid     = module.tack_server[each.value.peer].vmid
  kind     = "qemu"
  path     = "/var/lib/rancher/k3s/server/manifests/member-${each.value.vmid}.yaml"
  content = templatefile("${path.module}/files/k3s-member.yaml.tftpl", {
    node_name = module.tack_server[each.key].node_name
  })
}

output "tack_k3s" {
  description = "Production k3s VM identity, addresses, and nonsecret cluster configuration."
  value = var.k3s_phase == "absent" ? null : {
    vmid     = module.tack_server[local.k3s_initial_server].vmid
    node     = module.configuration.tack_k3s.guest.node
    hostname = module.configuration.tack_k3s.guest.hostname
    ipv6     = module.configuration.tack_k3s.guest.ipv6
    cluster  = module.tack_server[local.k3s_initial_server].cluster
  }
}
