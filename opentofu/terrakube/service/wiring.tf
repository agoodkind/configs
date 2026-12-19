# This file wires shared contracts, K3s, cloudflared, artifacts, Cloudflare Mesh, and merged secret maps for terrakube/service.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "inventory" {
  source = "../../hosts/vp6670"
}

module "vault_proxmox_vp6670" {
  source = "../../modules/contracts/vaults/proxmox_vp6670"
}

module "vault_terrakube" {
  source = "../../modules/contracts/vaults/terrakube"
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
  terrakube_secrets = merge(local.base_terrakube_secrets, {
    terrakube-api-secrets      = merge(local.api_storage_credentials, local.api_secret_values)
    terrakube-registry-secrets = merge(local.api_storage_credentials, local.registry_secret_values)
  })
}
