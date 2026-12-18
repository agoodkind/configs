# This file combines shared settings and credentials that Terrakube uses to configure K3s and its services.

module "contracts" {
  source = "../../modules/contracts"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "artifacts" {
  source = "../../modules/configuration/artifacts"
}

module "k3s" {
  source = "../../modules/platform/k3s"

  servers                      = local.k3s_servers
  initial_server               = local.k3s_initial_server
  k3s_artifact                 = local.k3s_artifact
  cluster_network              = local.cluster_network
  snapshots_enabled            = local.k3s_snapshots_enabled
  server_token                 = local.k3s_server_token
  server_token_version         = local.k3s_server_token_version
  registry_credentials         = local.k3s_registry_credentials
  registry_credentials_version = local.k3s_registry_credentials_version
}

module "cloudflared" {
  source = "../../modules/platform/cloudflared"

  guest            = local.cloudflared.guest
  tunnel_id        = local.cloudflared.tunnel_id
  token            = local.cloudflared.token
  token_version    = local.cloudflared.token_version
  connector_count  = local.cloudflared.connector_count
  namespace        = local.cloudflared.namespace
  connector_prefix = local.cloudflared.connector_prefix
  manifest_prefix  = local.cloudflared.manifest_prefix
  revision_label   = local.cloudflared.revision_label
  image            = local.cloudflared.image

  depends_on = [pveguest_file.namespace]
}

module "cloudflare_mesh" {
  source = "../../modules/platform/cloudflare-mesh"

  namespace     = local.cloudflare_mesh.namespace
  image         = local.cloudflare_mesh.image
  token         = ephemeral.onepassword_item.mesh_node_token.password
  token_version = local.cloudflare_mesh.token_version

  depends_on = [pveguest_file.namespace]
}

locals {
  proxmox_nodes = {
    (local.host.name) = {
      endpoint  = local.host.api_endpoint
      api_token = format(local.proxmox_token_format, module.contracts.proxmox_token_principal, ephemeral.onepassword_item.proxmox_api_token.password)
      insecure  = local.proxmox_insecure
    }
  }

  kubernetes_client = {
    host                   = format(local.kubernetes_url_format, local.terrakube.address)
    cluster_ca_certificate = module.terrakube_contracts.k3s_cluster_ca_certificate
    client_certificate     = one(ephemeral.onepassword_item.cluster_admin_client_certificate.file).content
    client_key             = one(ephemeral.onepassword_item.cluster_admin_client_key.file).content
  }

  terrakube_vault_id = module.contracts.onepassword_vaults.terrakube
  connect_secret_data = {
    (local.connect_file) = one(ephemeral.onepassword_item.connect_credentials.file).content
  }

  connect_chart_values = yamlencode({
    connect = {
      create          = local.connect_enabled
      applicationName = local.connect_name
      serviceType     = local.connect_service_type
      credentialsName = one(kubernetes_secret_v1.connect.metadata).name
      credentialsKey  = local.connect_file
      api             = { httpPort = local.connect_api_port }
      podAnnotations = {
        (local.connect_revision_key) = tostring(local.connect_revision)
      }
    }
    operator = { create = local.operator_enabled }
  })

  terrakube_secrets = merge(local.base_terrakube_secrets, {
    terrakube-api-secrets      = merge(local.api_storage_credentials, local.api_secret_values)
    terrakube-registry-secrets = merge(local.api_storage_credentials, local.registry_secret_values)
  })
}
