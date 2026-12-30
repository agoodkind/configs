# This file wires global contracts, site domains, Proxmox host modules, K3s server settings, and discovered tenant RBAC inputs for kubernetes/infra/collingwood.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "sso_contracts" {
  source = "../../../modules/contracts/sso-oidc"
}

module "site" {
  source      = "../../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "executor_placement" {
  source = "../../../modules/contracts/kubernetes/infra-executors"
}

module "vp6670" {
  source = "../../../hosts/collingwood/vp6670/infra-guests"
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  depends_on = [pveguest_file.storage_unit]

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
  oidc                         = local.k3s_oidc
}

module "otel_agent" {
  source = "../../../modules/kubernetes/otel-agent"

  cluster_name = local.otel_agent_cluster_name

  depends_on = [module.k3s]
}

locals {
  hosts = {
    (module.vp6670.host.name) = module.vp6670.host
  }

  proxmox_api_token = trimspace(var.proxmox_api_token)

  proxmox_nodes = {
    for host_name, host in local.hosts :
    host_name => {
      endpoint  = host.api_endpoint
      api_token = local.proxmox_api_token
      insecure  = local.proxmox_tls_insecure
    }
  }

  initial_guest   = module.vp6670.guests.infra-k3s-1
  worker_guest    = module.vp6670.guests.infra-k3s-2
  executor_guest  = module.vp6670.guests.infra-k3s-3
  executor_worker = module.executor_placement.worker
  executor_label  = format(local.worker_label_format, local.executor_worker.key, local.executor_worker.value)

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
      node     = local.worker_guest.node
      vmid     = local.worker_guest.vmid
      hostname = local.worker_guest.hostname
      address  = local.worker_guest.address
    }
    (local.executor_guest.name) = {
      node        = local.executor_guest.node
      vmid        = local.executor_guest.vmid
      hostname    = local.executor_guest.hostname
      address     = local.executor_guest.address
      node_labels = [local.executor_label]
      node_taints = [format(local.worker_taint_format, local.executor_label, local.executor_worker.effect)]
    }
  }

  k3s_api_hostname = format(
    local.k3s_api_hostname_format,
    local.k3s_api_subdomain_prefix,
    module.site.networks.vmnet.domain,
  )

  k3s_api_endpoint             = format(local.k3s_api_endpoint_format, local.k3s_api_hostname)
  k3s_tls_sans                 = [local.k3s_api_hostname]
  k3s_cluster_ca_certificate   = var.cluster_ca_certificate
  k3s_admin_client_certificate = var.cluster_admin_client_certificate
  k3s_admin_client_key         = var.cluster_admin_client_key

  k3s_artifact = {
    version = local.k3s_version
    url = format(
      local.k3s_download_url_format,
      replace(local.k3s_version, local.k3s_url_plus_search, local.k3s_url_plus_replacement),
    )
    sha256 = local.k3s_sha256
  }

  k3s_server_token = trimspace(var.k3s_server_token)

  k3s_registry_credentials = {
    username = local.k3s_registry_username
    token    = trimspace(var.ghcr_pull_token)
  }

  tenant_root  = format(local.tenant_path_format, path.module, local.tenant_root_relative)
  tenant_files = fileset(local.tenant_root, local.tenant_glob)

  tenant_configs = {
    for rel_path in local.tenant_files :
    rel_path => jsondecode(file(format(local.tenant_path_format, local.tenant_root, rel_path)))
  }

  cluster_tenant_configs = {
    for config in values(local.tenant_configs) :
    config.namespace => config
    if config.cluster == local.cluster_name
  }

  tenants = {
    for namespace, config in local.cluster_tenant_configs :
    namespace => {
      deployer_name     = format(local.deployer_name_format, namespace)
      token_secret_name = format(local.deployer_token_secret_format, namespace)
    }
  }

  auth_delegator_tenants = {
    for namespace, config in local.cluster_tenant_configs :
    namespace => {
      binding_name    = format(local.auth_delegator_binding_format, namespace)
      service_account = lookup(config, local.auth_delegator_sa_key, local.empty_string)
    }
    if lookup(config, local.auth_delegator_sa_key, local.empty_string) != local.empty_string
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
}
