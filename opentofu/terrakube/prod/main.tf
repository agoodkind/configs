# Provision a dedicated VM and K3s server for Terrakube.

module "configuration" { source = "../../modules/terrakube/prod/configuration" }
module "artifacts" { source = "../../modules/configuration/artifacts" }
module "contracts" { source = "../../modules/contracts" }

locals {
  guest       = module.configuration.guest
  dashboard   = module.configuration.dashboard
  credentials = var.vault_terrakube_credentials
  api_token   = "${module.contracts.proxmox_token_principal}=${var.vault_proxmox_token_secret}"
}

data "http" "github_keys" {
  url = "https://github.com/${module.contracts.shared_vars.github_ssh_keys_user}.keys"
}

module "github_keys" {
  source        = "../../modules/github-keys"
  response_body = data.http.github_keys.response_body
}

module "vm" {
  source = "../../modules/platform/cloud-vm"
  guest  = merge(local.guest, { mac_address = local.vf.mac })
  cloud_image = {
    url       = module.artifacts.debian_generic_image.url
    sha512    = module.artifacts.debian_generic_image.sha512
    file_name = "terrakube-${module.artifacts.debian_generic_image.file_name}"
  }
  network_data_file_id = proxmox_virtual_environment_file.network.id
  vm_capacity          = { cores = 8, memory_mib = 16384, disk_gib = 120 }
  tags                 = ["terrakube", "k3s"]
  pci_mapping          = proxmox_hardware_mapping_pci.terrakube.name
  initialization = {
    public_keys     = module.github_keys.public_keys
    packages        = ["qemu-guest-agent", "ca-certificates", "ethtool", "iptables", "netplan.io"]
    filename_prefix = "terrakube"
  }
}

module "k3s" {
  source                       = "../../modules/platform/k3s"
  guest                        = module.vm.guest
  k3s_artifact                 = module.artifacts.k3s
  cluster_network              = module.configuration.cluster_network
  snapshots_enabled            = false
  server_token                 = local.credentials.k3s_token
  server_token_version         = 1
  registry_credentials         = local.credentials.registry
  registry_credentials_version = 1
}

output "private_dashboard" {
  description = "Terrakube URL and private address for authorized clients."
  value       = { url = "https://${local.dashboard.hostname}", ipv6 = local.dashboard.ipv6 }
}
