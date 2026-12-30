# This file wires contract, K3s, and Tack cluster modules that kubernetes/tack-prod/collingwood connects using definitions from hosts.tf, k3s.tf, and secrets.tf.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "inventory" {
  source = "../../../hosts/collingwood/vp6670/guests"
}

module "r640_inventory" {
  source = "../../../hosts/collingwood/r640/guests"
}

module "site" {
  source      = "../../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "cluster_contract" {
  source = "../../../modules/contracts/kubernetes/tack-prod/collingwood"

  vmnet_domain = module.site.networks.vmnet.domain
}

module "seaweedfs_contract" {
  source = "../../../modules/contracts/seaweedfs/prod"

  vmnet_domain = module.site.networks.vmnet.domain
}

locals {
  secrets_kv_mount                 = module.secrets_contracts.kv_mount
  vault_role_id                    = trimspace(var.vault_role_id)
  vault_secret_id                  = trimspace(var.vault_secret_id)
  proxmox_api_token                = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
  proxmox_r640_api_token           = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_r640_api_token.data.value))
  s3_access_key                    = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_access_key.data.value))
  s3_secret_key                    = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_secret_key.data.value))
  k3s_server_token                 = trimspace(tostring(ephemeral.vault_kv_secret_v2.k3s_server_token.data.value))
  ghcr_pull_token                  = trimspace(tostring(ephemeral.vault_kv_secret_v2.ghcr_pull_token.data.value))
  cluster_admin_client_certificate = tostring(ephemeral.vault_kv_secret_v2.cluster_admin_client_certificate.data.value)
  cluster_admin_client_key         = tostring(ephemeral.vault_kv_secret_v2.cluster_admin_client_key.data.value)
  smtp2go_api_key                  = trimspace(tostring(ephemeral.vault_kv_secret_v2.smtp2go_api_key.data.value))
  alertmanager_smarthost           = format(local.alertmanager_smarthost_format, module.contracts.shared_vars.smtp_host, module.contracts.shared_vars.smtp_port)
  alertmanager_smtp_from           = format(local.alertmanager_smtp_from_format, local.alertmanager_smtp_from_local, module.contracts.shared_vars.smtp_from_domain)
  alertmanager_recipient           = module.contracts.cloudflare_owner_email
  k3s_snapshot_endpoint            = format(local.k3s_snapshot_endpoint_format, module.seaweedfs_contract.hostname, local.k3s_snapshot_port)
  fdb_backup_host                  = module.seaweedfs_contract.hostname
  node_labels = merge(
    {
      for name, server in local.k3s_servers : name => {
        hostname = server.hostname
        labels   = local.vp6670_node_labels
      }
    },
    {
      for name, agent in local.k3s_agents : name => {
        hostname = agent.hostname
        labels   = local.r640_node_labels
      }
    },
  )
  storage_unit_files = merge(
    merge([
      for server_name, server in local.k3s_servers : {
        for unit in local.storage_units :
        format(local.storage_unit_key_format, server_name, unit) => {
          node        = server.node
          vmid        = server.vmid
          kind        = server.kind
          path        = format(local.storage_unit_path_format, unit)
          source_file = format(local.storage_unit_file_format, path.module, unit)
        }
      }
    ]...),
    merge([
      for agent_name, agent in local.k3s_agents : {
        for unit in local.agent_storage_units :
        format(local.storage_unit_key_format, agent_name, unit) => {
          node        = agent.node
          vmid        = agent.vmid
          kind        = agent.kind
          path        = format(local.storage_unit_path_format, unit)
          source_file = format(local.storage_unit_file_format, path.module, unit)
        }
      }
    ]...),
  )
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  depends_on = [pveguest_file.storage_unit]

  servers             = local.k3s_servers
  agents              = local.k3s_agents
  initial_server      = local.k3s_initial_server
  taint_control_plane = local.k3s_taint_control_plane
  ca_hash             = local.k3s_ca_hash
  tls_sans            = local.k3s_tls_sans
  k3s_artifact        = local.k3s_artifact
  cluster_network     = local.k3s_cluster_network
  snapshots_enabled   = local.k3s_snapshots_enabled
  snapshot            = local.k3s_snapshot
  snapshot_credentials = {
    access_key = local.s3_access_key
    secret_key = local.s3_secret_key
  }
  snapshot_credentials_version = local.k3s_snapshot_credentials_version
  server_token                 = local.k3s_server_token
  server_token_version         = local.k3s_server_token_version
  registry_credentials = {
    username = local.k3s_registry_username
    token    = local.ghcr_pull_token
  }
  registry_credentials_version = local.k3s_registry_credentials_version
}

module "tack_cluster" {
  source = "../../../modules/tack/cluster"

  secrets_kv_mount            = local.secrets_kv_mount
  secret_prefix               = local.deployer_token_secret_prefix
  deployer_token_title        = local.deployer_token_title
  tidb_operator_chart_version = local.tidb_operator_chart_version
  fdb_backup                  = local.fdb_backup
  fdb_backup_credentials = {
    access_key = local.s3_access_key
    secret_key = local.s3_secret_key
  }

  depends_on = [module.k3s]
}

module "otel_agent" {
  source = "../../../modules/kubernetes/otel-agent"

  cluster_name      = local.otel_agent_cluster_name
  namespace         = one(kubernetes_namespace_v1.monitoring.metadata).name
  create_namespace  = local.otel_agent_create_namespace
  scrape_namespaces = [local.monitoring_scrape_namespace]

  depends_on = [
    module.tack_cluster,
    kubernetes_namespace_v1.monitoring,
  ]
}
