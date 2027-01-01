# This file wires contracts, Collingwood r640 guest inventory, OpenBao credentials, node labels, and module.k3s for kubernetes/monitoring/collingwood.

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

module "cluster_contract" {
  source = "../../../modules/contracts/kubernetes/monitoring/collingwood"

  vmnet_domain = module.site.networks.vmnet.domain
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "r640_inventory" {
  source = "../../../hosts/collingwood/r640/guests"
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  depends_on = [vault_kv_secret_v2.k3s_server_token]

  servers              = local.k3s_servers
  initial_server       = local.k3s_initial_server
  taint_control_plane  = local.k3s_taint_control_plane
  ca_hash              = local.k3s_ca_hash
  tls_sans             = local.k3s_tls_sans
  k3s_artifact         = local.k3s_artifact
  cluster_network      = local.k3s_cluster_network
  snapshots_enabled    = local.k3s_snapshots_enabled
  enable_servicelb     = local.k3s_enable_servicelb
  server_token         = local.k3s_server_token
  server_token_version = local.k3s_server_token_version
  oidc                 = local.k3s_oidc
}

module "cert_manager" {
  source = "../../../modules/kubernetes/cert-manager"

  depends_on = [kubernetes_config_map_v1.coredns_custom]
}

module "monitoring_contracts" {
  source      = "../../../modules/contracts/monitoring"
  root_domain = module.contracts.root_domain
}

module "certificate_issuer" {
  source = "../../../modules/kubernetes/cert-manager/cloudflare-issuer"

  namespace      = module.cert_manager.namespace
  email          = module.contracts.cloudflare_owner_email
  dns_names      = [module.monitoring_contracts.otel_hostname]
  dns_token      = trimspace(ephemeral.vault_kv_secret_v2.acme_dns.data.value)
  token_revision = local.acme_token_revision
}

locals {
  acme_manifest   = jsondecode(file(format(local.acme_path_format, path.module, local.acme_manifest_file)))
  acme_token_path = format(local.acme_path_format, local.acme_manifest.vault, local.acme_token_item)
}

module "otel_agent" {
  source = "../../../modules/kubernetes/otel-agent"

  cluster_name     = local.otel_agent_cluster_name
  namespace        = one(kubernetes_namespace_v1.monitoring.metadata).name
  create_namespace = local.otel_agent_create_namespace
  otlp_endpoint    = local.otel_agent_otlp_endpoint

  depends_on = [
    module.k3s,
    kubernetes_namespace_v1.monitoring,
  ]
}

locals {
  secrets_kv_mount                 = module.secrets_contracts.kv_mount
  vault_role_id                    = trimspace(var.vault_role_id)
  vault_secret_id                  = trimspace(var.vault_secret_id)
  proxmox_r640_api_token           = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_r640_api_token.data.value))
  k3s_server_token_payload         = jsonencode({ value = ephemeral.random_password.k3s_server_token.result })
  k3s_server_token                 = trimspace(tostring(ephemeral.vault_kv_secret_v2.k3s_server_token.data.value))
  cluster_admin_client_certificate = tostring(ephemeral.vault_kv_secret_v2.cluster_admin_client_certificate.data.value)
  cluster_admin_client_key         = tostring(ephemeral.vault_kv_secret_v2.cluster_admin_client_key.data.value)
  deployer_token_payload           = jsonencode({ value = kubernetes_secret_v1.monitoring_deployer_token.data.token })

  r640_host = module.r640_inventory.host

  pveguest_nodes = {
    (local.r640_host.name) = {
      endpoint  = local.r640_host.api_endpoint
      api_token = local.proxmox_r640_api_token
      insecure  = local.proxmox_tls_insecure
    }
  }

  monitoring_k3s_1 = module.r640_inventory.guests.monitoring-k3s-1

  k3s_servers = {
    (local.monitoring_k3s_1.name) = {
      node     = local.monitoring_k3s_1.node
      vmid     = local.monitoring_k3s_1.vmid
      hostname = local.monitoring_k3s_1.hostname
      address  = local.monitoring_k3s_1.address
    }
  }

  node_labels = {
    (local.monitoring_k3s_1.name) = {
      hostname = local.monitoring_k3s_1.hostname
      labels = {
        (local.topology_zone_label) = local.r640_host.name
      }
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

  k3s_cluster_network = {
    pod_cidr     = local.k3s_pod_cidr
    service_cidr = local.k3s_service_cidr
    dns_address  = local.k3s_dns_address
  }
}
