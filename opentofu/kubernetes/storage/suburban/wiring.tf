# This file wires contracts, Suburban host inventory, OpenBao credentials, disk mount units, and module.k3s for kubernetes/storage/suburban.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "sso_contracts" {
  source = "../../../modules/contracts/sso-oidc"
}

module "site" {
  source      = "../../../sites/suburban"
  root_domain = module.contracts.root_domain
}

module "cluster_contract" {
  source = "../../../modules/contracts/kubernetes/storage/suburban"

  vmnet_domain = module.site.networks.vmnet.domain
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "p8z68_inventory" {
  source = "../../../hosts/suburban/p8z68"
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  depends_on = [pveguest_file.storage_unit, vault_kv_secret_v2.k3s_server_token]

  servers              = local.k3s_servers
  initial_server       = local.k3s_initial_server
  taint_control_plane  = local.k3s_taint_control_plane
  tls_sans             = local.k3s_tls_sans
  k3s_artifact         = local.k3s_artifact
  cluster_network      = local.k3s_cluster_network
  snapshots_enabled    = local.k3s_snapshots_enabled
  enable_servicelb     = local.k3s_enable_servicelb
  server_token         = local.k3s_server_token
  server_token_version = local.k3s_server_token_version
  oidc                 = local.k3s_oidc
}

locals {
  secrets_kv_mount                 = module.secrets_contracts.kv_mount
  vault_role_id                    = trimspace(var.vault_role_id)
  vault_secret_id                  = trimspace(var.vault_secret_id)
  proxmox_api_token                = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
  k3s_server_token_payload         = jsonencode({ value = ephemeral.random_password.k3s_server_token.result })
  k3s_server_token                 = trimspace(tostring(ephemeral.vault_kv_secret_v2.k3s_server_token.data.value))
  cluster_admin_client_certificate = tostring(ephemeral.vault_kv_secret_v2.cluster_admin_client_certificate.data.value)
  cluster_admin_client_key         = tostring(ephemeral.vault_kv_secret_v2.cluster_admin_client_key.data.value)
  deployer_token_payload           = jsonencode({ value = kubernetes_secret_v1.seaweedfs_deployer_token.data.token })

  p8z68_host = module.p8z68_inventory.host

  pveguest_nodes = {
    (local.p8z68_host.pveguest_node_key) = {
      endpoint  = local.p8z68_host.api_endpoint
      api_token = local.proxmox_api_token
      insecure  = local.proxmox_tls_insecure
      node_name = local.p8z68_host.proxmox_node
    }
  }

  storage_qa_k3s_1 = module.p8z68_inventory.guests.storage-qa-k3s-1

  k3s_servers = {
    (local.storage_qa_k3s_1.name) = {
      node     = local.storage_qa_k3s_1.node
      vmid     = local.storage_qa_k3s_1.vmid
      hostname = local.storage_qa_k3s_1.hostname
      address  = local.storage_qa_k3s_1.address
    }
  }

  storage_unit_files = merge([
    for server_name, server in { (local.storage_qa_k3s_1.name) = local.storage_qa_k3s_1 } : {
      for unit in local.storage_units :
      format(local.storage_unit_key_format, server_name, unit) => {
        node        = server.node
        vmid        = server.vmid
        kind        = server.kind
        path        = format(local.storage_unit_path_format, unit)
        source_file = format(local.storage_unit_file_format, path.module, unit)
      }
    }
  ]...)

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

  k3s_cluster_network = {
    pod_cidr     = local.k3s_pod_cidr
    service_cidr = local.k3s_service_cidr
    dns_address  = local.k3s_dns_address
    ipv4 = {
      node_cidr    = module.site.networks.vmnet.ipv4
      pod_cidr     = local.k3s_ipv4_pod_cidr
      service_cidr = local.k3s_ipv4_svc_cidr
    }
  }
}
