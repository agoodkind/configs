# This file wires global contracts, site domains, Proxmox host modules, K3s server settings, and discovered tenant RBAC inputs for kubernetes/infra/collingwood.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "site" {
  source      = "../../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "vp6670" {
  source = "../../../hosts/vp6670/guests"
}

module "artifacts" {
  source = "../../../modules/configuration/artifacts"
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  servers                      = local.k3s_servers
  agents                       = local.k3s_agents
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

module "cloudflare_mesh" {
  source = "../../../modules/platform/cloudflare-mesh"

  namespace     = local.cloudflare_mesh_namespace
  image         = module.artifacts.cloudflare_mesh_image
  token         = ephemeral.onepassword_item.mesh_node_token.password
  token_version = local.cloudflare_mesh_token_version

  depends_on = [module.k3s]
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
  worker_guest  = module.vp6670.guests.infra-k3s-2

  k3s_servers = {
    (local.initial_guest.name) = {
      node     = local.initial_guest.node
      vmid     = local.initial_guest.vmid
      hostname = local.initial_guest.hostname
      address  = local.initial_guest.address
    }
  }

  k3s_agents = {
    (local.worker_guest.name) = {
      node         = local.worker_guest.node
      vmid         = local.worker_guest.vmid
      hostname     = local.worker_guest.hostname
      address      = local.worker_guest.address
      ipv4_address = cidrhost(module.site.networks.vmnet.ipv4, local.worker_guest.vmid)
    }
  }

  k3s_api_hostname = format(
    local.k3s_api_hostname_format,
    local.k3s_api_subdomain_prefix,
    module.site.networks.vmnet.domain,
  )

  k3s_api_endpoint             = format(local.k3s_api_endpoint_format, local.k3s_api_hostname)
  k3s_tls_sans                 = [local.k3s_api_hostname]
  k3s_cluster_ca_certificate   = one(ephemeral.onepassword_item.cluster_ca_certificate.file).content
  k3s_admin_client_certificate = one(ephemeral.onepassword_item.cluster_admin_client_certificate.file).content
  k3s_admin_client_key         = one(ephemeral.onepassword_item.cluster_admin_client_key.file).content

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

  tenant_root  = format(local.tenant_path_format, path.module, local.tenant_root_relative)
  tenant_files = fileset(local.tenant_root, local.tenant_glob)

  tenant_configs = {
    for rel_path in local.tenant_files :
    rel_path => jsondecode(file(format(local.tenant_path_format, local.tenant_root, rel_path)))
  }

  tenant_vault_names = {
    for config in values(local.tenant_configs) :
    config.namespace => config.vault
    if config.cluster == local.cluster_name
  }

  tenants = {
    for namespace, vault_name in local.tenant_vault_names :
    namespace => {
      vault_name        = vault_name
      deployer_name     = format(local.deployer_name_format, namespace)
      token_secret_name = format(local.deployer_token_secret_format, namespace)
      token_version     = lookup(local.tenant_token_version_overrides, namespace, local.default_tenant_token_version)
    }
  }

  tenant_vault_ids = {
    for namespace, vault in data.onepassword_vault.tenant :
    namespace => vault.uuid
  }

  tenant_namespace_names = {
    for namespace, ns in kubernetes_namespace_v1.tenant :
    namespace => one(ns.metadata).name
  }

  tenant_service_account_names = {
    for namespace, sa in kubernetes_service_account_v1.deployer :
    namespace => one(sa.metadata).name
  }

  tenant_role_names = {
    for namespace, role in kubernetes_role_v1.deployer :
    namespace => one(role.metadata).name
  }

  tenant_deployer_tokens = {
    for namespace, secret in kubernetes_secret_v1.deployer_token :
    namespace => lookup(secret.data, local.secret_token_data_key, local.lookup_default)
  }

  tenant_cluster_cas = {
    for namespace, secret in kubernetes_secret_v1.deployer_token :
    namespace => lookup(secret.data, local.secret_ca_data_key, local.lookup_default)
  }
}
