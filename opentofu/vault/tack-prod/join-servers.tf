module "k3s_join_server_vm" {
  source                = "../../modules/platform/cloud-vm"
  for_each              = module.configuration.k3s_join_servers
  guest                 = each.value
  smbios_family         = "k3s-server"
  cloud_image           = null
  shared_cloud_image_id = module.tack_k3s_vm.cloud_image_id
  vm_capacity           = module.configuration.vm_capacity
  tags                  = module.configuration.vm_recipe.tags
  pci_mapping           = proxmox_hardware_mapping_pci.guest[each.key].name
  initialization = {
    public_keys     = []
    packages        = module.configuration.vm_recipe.packages
    filename_prefix = module.configuration.vm_recipe.filename_prefix
  }
}

module "k3s_join_server_base" {
  for_each = module.k3s_join_server_vm
  source   = "../../modules/base"

  node = each.value.guest.node
  vmid = each.value.vmid
  kind = "qemu"
  name = each.value.guest.service_key

  networkd_wait_online_enabled = true

  public_keys                              = []
  authorized_key_lines                     = []
  restricted_key_lines                     = []
  timezone                                 = local.k3s_preparation.timezone
  login_dir                                = local.k3s_preparation.login_dir
  revision                                 = local.k3s_preparation.revision
  revision_file                            = local.k3s_preparation.revision_file
  scripts_updater_activation_run           = local.k3s_preparation.scripts_updater_activation_run
  scripts_updater_randomized_delay_seconds = local.k3s_preparation.scripts_updater_randomized_delay_seconds
}

module "k3s_join_server" {
  source   = "../../modules/platform/k3s"
  for_each = module.k3s_join_server_vm

  guest             = each.value.guest
  k3s_artifact      = module.configuration.tack_k3s.artifact
  cluster_network   = module.configuration.tack_k3s.cluster_network
  snapshot          = module.configuration.tack_k3s.snapshot
  snapshots_enabled = module.configuration.snapshots_enabled
  snapshot_credentials = {
    access_key = trimspace(var.vault_seaweedfs_s3_access_key)
    secret_key = trimspace(var.vault_seaweedfs_s3_secret_key)
  }
  snapshot_credentials_version = module.configuration.tack_k3s.snapshot_credentials_version
  server_token                 = trimspace(var.vault_tack_k3s_server_token)
  server_token_version         = module.configuration.tack_k3s.server_token_version
  join = {
    url            = module.tack_k3s.cluster.endpoint
    server_ca_hash = module.configuration.tack_k3s.server_ca_hash
  }
  taints = module.configuration.tack_k3s.join_server_taints

  registry_credentials = {
    username = module.configuration.vm_recipe.registry_username
    token    = var.vault_tack_ghcr_pull_token
  }
  registry_credentials_version = module.configuration.tack_k3s_application.registry_credentials_version

  depends_on = [module.k3s_join_server_base, module.tack_k3s]
}
