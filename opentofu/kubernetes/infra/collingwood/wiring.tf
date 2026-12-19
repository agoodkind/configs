# This file wires global contracts, site domains, Proxmox host modules, and K3s server settings for kubernetes/infra/collingwood.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "site" {
  source      = "../../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "vp6670" {
  source = "../../../hosts/vp6670"
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  servers                      = local.k3s_servers
  initial_server               = local.k3s_initial_server
  tls_sans                     = local.k3s_tls_sans
  k3s_artifact                 = local.k3s_artifact
  cluster_network              = local.k3s_cluster_network
  snapshots_enabled            = local.k3s_snapshots_enabled
  server_token                 = local.k3s_server_token
  server_token_version         = local.k3s_server_token_version
  registry_credentials         = local.k3s_registry_credentials
  registry_credentials_version = local.k3s_registry_credentials_version
}

locals {
  hosts = {
    (module.vp6670.host.name) = module.vp6670.host
  }

  host_vault_names = {
    for host_name, host in local.hosts :
    host_name => host.vault
  }

  proxmox_vault_ids = {
    for host_name, vault in data.onepassword_vault.proxmox :
    host_name => vault.uuid
  }

  proxmox_api_tokens = {
    for host_name, item in ephemeral.onepassword_item.proxmox_api_token :
    host_name => item.password
  }

  proxmox_nodes = {
    for host_name, host in local.hosts :
    host_name => {
      endpoint = host.api_endpoint
      api_token = format(
        local.proxmox_token_format,
        module.contracts.proxmox_token_principal,
        lookup(local.proxmox_api_tokens, host_name, local.lookup_default),
      )
      insecure = local.proxmox_tls_insecure
    }
  }

  initial_guest = module.vp6670.guests.onepassword-connect

  k3s_servers = {
    (local.initial_guest.name) = {
      node     = local.initial_guest.node
      vmid     = local.initial_guest.vmid
      hostname = local.initial_guest.hostname
      address  = local.initial_guest.address
    }
  }

  k3s_api_hostname = format(
    local.k3s_api_hostname_format,
    local.k3s_api_subdomain_prefix,
    module.site.networks.vmnet.domain,
  )

  k3s_tls_sans = [local.k3s_api_hostname]

  k3s_artifact = {
    version = local.k3s_version
    url = format(
      local.k3s_download_url_format,
      replace(local.k3s_version, local.k3s_url_plus_search, local.k3s_url_plus_replacement),
    )
    sha256 = local.k3s_sha256
  }

  k3s_server_token = trimspace(ephemeral.onepassword_item.k3s_server_token.password)

  k3s_registry_credentials = {
    username = local.k3s_registry_username
    token    = ephemeral.onepassword_item.ghcr_pull_token.password
  }
}
