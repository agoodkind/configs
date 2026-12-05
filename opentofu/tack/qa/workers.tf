module "tack_k3s_worker_vm" {
  source                = "../../modules/platform/cloud-vm"
  providers             = { proxmox = proxmox.suburban }
  guest                 = merge(module.configuration.tack_k3s_worker.guest, { bridge = module.configuration.placement.vmnet.bridge })
  smbios_family         = "k3s-worker"
  cloud_image           = null
  shared_cloud_image_id = module.tack_k3s_vm.cloud_image_id
  vm_capacity           = module.configuration.tack_k3s_worker.capacity
  tags                  = module.configuration.vm_recipe.tags
  initialization = {
    public_keys     = local.k3s_preparation.public_keys
    packages        = module.configuration.vm_recipe.packages
    filename_prefix = module.configuration.vm_recipe.filename_prefix
  }
}

module "tack_k3s_worker_base" {
  source = "../../modules/base"

  node = module.tack_k3s_worker_vm.guest.node
  vmid = module.tack_k3s_worker_vm.vmid
  kind = "qemu"
  name = module.tack_k3s_worker_vm.guest.service_key

  networkd_wait_online_enabled = true

  public_keys                              = local.k3s_preparation.public_keys
  restricted_key_lines                     = []
  timezone                                 = local.k3s_preparation.timezone
  login_dir                                = local.k3s_preparation.login_dir
  revision                                 = local.k3s_preparation.revision
  revision_file                            = local.k3s_preparation.revision_file
  scripts_updater_activation_run           = local.k3s_preparation.scripts_updater_activation_run
  scripts_updater_randomized_delay_seconds = local.k3s_preparation.scripts_updater_randomized_delay_seconds
}

module "tack_k3s_worker" {
  source              = "../../modules/platform/k3s-agent"
  guest               = module.tack_k3s_worker_vm.guest
  server_ipv6         = module.configuration.tack_k3s.guest.ipv6
  artifact            = module.configuration.tack_k3s.artifact
  build_uuid          = module.tack_k3s_worker_vm.build_uuid
  agent_token         = trimspace(var.tack_qa_k3s_worker_token)
  agent_token_version = module.configuration.tack_k3s_worker.bootstrap_token_version
  taints              = ["tack.goodkind.io/migration=qa:NoSchedule"]
  node_labels         = module.configuration.tack_k3s_worker.node_labels
  registry_credentials = {
    username = module.configuration.vm_recipe.registry_username
    token    = var.vault_tack_qa_ghcr_pull_token
  }
  registry_credentials_version = module.configuration.tack_k3s_application.registry_credentials_version
  depends_on                   = [module.tack_k3s_worker_base]
}
