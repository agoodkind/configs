# Provision a K3s server from its assigned host and cluster settings.

locals {
  server    = var.guest
  node_name = "server-${local.server.vmid}-${lower(module.vm.build_uuid)}"
  runtime_guest = {
    node              = local.server.node
    node_name         = local.server.node_name
    vmid              = module.vm.vmid
    hostname          = local.server.hostname
    service_key       = local.server.service_key
    bridge            = local.server.bridge
    mac_address       = local.server.mac_address
    ipv6_cidr         = local.server.ipv6_cidr
    ipv6_gateway      = local.server.ipv6_gateway
    dns_servers       = local.server.dns_servers
    datastore_id      = local.server.datastore_id
    image_datastore   = local.server.image_datastore
    snippet_datastore = local.server.snippet_datastore
  }
}

module "vm" {
  source                = "../cloud-vm"
  smbios_family         = "k3s-server"
  shared_cloud_image_id = var.cloud_image_id
  guest                 = local.server
  cloud_image           = null
  vm_capacity           = var.vm_capacity
  tags                  = var.recipe.tags
  pci_mapping           = var.pci_mapping
  single_vf_network     = local.server.bridge == null
  started               = var.started
  initialization = {
    public_keys     = []
    packages        = var.recipe.packages
    filename_prefix = var.recipe.filename_prefix
  }
}

module "base" {
  source = "../../base"

  node = module.vm.guest.node
  vmid = module.vm.vmid
  kind = "qemu"
  name = module.vm.guest.service_key

  networkd_wait_online_enabled = null

  public_keys                              = []
  authorized_key_lines                     = []
  restricted_key_lines                     = []
  timezone                                 = var.recipe.timezone
  login_dir                                = var.base.login_dir
  revision                                 = var.base.revision
  revision_file                            = var.base.revision_file
  scripts_updater_activation_run           = var.base.scripts_updater_activation_run
  scripts_updater_randomized_delay_seconds = var.base.scripts_updater_randomized_delay_seconds
}

# Netplan requests this unit on every boot, even after systemctl disable.
resource "pveguest_systemd_unit" "networkd_wait_online" {
  node = module.vm.guest.node
  vmid = module.vm.vmid
  kind = "qemu"

  name    = "systemd-networkd-wait-online.service"
  enabled = false
  active  = false
  masked  = true
}

module "server" {
  source    = "../k3s"
  node_name = local.node_name
  join_url  = var.bootstrap ? null : var.join_url

  guest                        = local.runtime_guest
  k3s_artifact                 = var.k3s_artifact
  cluster_network              = var.cluster_network
  snapshot                     = var.snapshot
  snapshots_enabled            = var.snapshots_enabled
  snapshot_credentials         = var.snapshot_credentials
  snapshot_credentials_version = var.snapshot_credentials_version
  server_token                 = var.bootstrap ? var.server_token : "K10${var.server_ca_hash}::server:${trimspace(var.server_token)}"
  server_token_version         = var.server_token_version * 2 + (var.bootstrap ? 0 : 1)

  registry_credentials         = var.registry_credentials
  registry_credentials_version = var.registry_credentials_version

  depends_on = [module.base, pveguest_systemd_unit.networkd_wait_online]
}
