# Provision Tack servers on nodes managed by one Proxmox API.

module "configuration" { source = "../../configuration/tack/prod" }
module "contracts" { source = "../../contracts" }

locals {
  assigned_servers = {
    for key, server in module.configuration.k3s_servers : key => server
    if module.configuration.k3s_hosts[server.node].installation == var.installation
  }
  assigned_hosts = toset([for server in local.assigned_servers : server.node])
}

module "k3s_host" {
  for_each = {
    for key, host in module.configuration.k3s_hosts : key => host
    if contains(local.assigned_hosts, key)
  }
  source = "../../platform/k3s-host"

  host = {
    key             = each.key
    node_name       = each.value.node_name
    image_datastore = each.value.guest.image_datastore
  }
  cloud_image     = module.configuration.tack_k3s.cloud_image
  sriov_interface = each.value.sriov == null ? null : each.value.sriov.primary
  guests = {
    for key, server in local.assigned_servers : key => {
      vmid     = server.vmid
      vf_index = server.vf_index
    } if server.node == each.key
  }
}

module "tack_server" {
  for_each = local.assigned_servers
  source   = "../../platform/k3s-server"

  guest          = each.value
  cloud_image_id = module.k3s_host[each.value.node].cloud_image_id
  vm_capacity    = module.configuration.vm_capacity
  recipe = {
    tags            = module.configuration.vm_recipe.tags
    packages        = module.configuration.vm_recipe.packages
    filename_prefix = "${module.configuration.vm_recipe.filename_prefix}-server"
    timezone        = module.configuration.vm_recipe.timezone
  }
  pci_mapping = lookup(module.k3s_host[each.value.node].pci_mappings, each.key, null)
  base = {
    login_dir                                = module.contracts.shared_vars.login_dir
    revision                                 = module.contracts.shared_vars.guest_prep_revision
    revision_file                            = module.contracts.shared_vars.guest_prep_revision_file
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
  started                      = !contains(var.deployment.stopped_guest_ids, each.value.vmid)
  bootstrap                    = each.value.peer == null
  join_url                     = each.value.join_url
  server_ca_hash               = var.deployment.server_ca_hash
  server_token                 = var.credentials.server_token
  registry_credentials         = var.credentials.registry
  snapshot_credentials         = var.credentials.snapshot
}

output "servers" { value = module.tack_server }

output "cloud_image_ids" { value = { for key, host in module.k3s_host : key => host.cloud_image_id } }
