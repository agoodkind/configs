# This file wires module calls and merged secret maps that terrakube/service uses to deploy Terrakube.

locals {
  terrakube_secrets = merge(local.terrakube_other_secrets, {
    terrakube-api-secrets      = merge(local.api_storage_credentials, local.terrakube_api_extra_secrets)
    terrakube-registry-secrets = merge(local.api_storage_credentials, local.terrakube_registry_extra_secrets)
  })
}

module "contracts" {
  source = "../../modules/contracts"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "k3s" {
  source = "../../modules/platform/k3s"

  servers              = local.k3s_servers
  initial_server       = local.k3s_initial_server
  k3s_artifact         = local.k3s_artifact
  cluster_network      = local.cluster_network
  snapshots_enabled    = local.k3s_snapshots_enabled
  server_token         = trimspace(ephemeral.onepassword_item.k3s_server_token.password)
  server_token_version = local.k3s_server_token_version
  registry_credentials = {
    username = local.k3s_registry_username
    token    = ephemeral.onepassword_item.ghcr_pull_token.password
  }
  registry_credentials_version = local.k3s_registry_credentials_version
}

module "cloudflared" {
  source = "../../modules/platform/cloudflared"

  guest            = local.cloudflared_guest
  tunnel_id        = module.terrakube_contracts.tunnel_name
  token            = trimspace(ephemeral.onepassword_item.cloudflared_tunnel_token.password)
  token_version    = local.cloudflared_token_version
  connector_count  = local.cloudflared_connector_count
  namespace        = local.namespace
  connector_prefix = local.cloudflared_prefix
  manifest_prefix  = local.cloudflared_manifest_prefix
  revision_label   = local.cloudflared_revision_label
  image            = local.images.cloudflared

  depends_on = [pveguest_file.namespace]
}

module "artifacts" {
  source = "../../modules/configuration/artifacts"
}

module "cloudflare_mesh" {
  source = "../../modules/platform/cloudflare-mesh"

  namespace     = local.cloudflare_mesh.namespace
  image         = local.cloudflare_mesh.image
  token         = ephemeral.onepassword_item.mesh_node_token.password
  token_version = local.cloudflare_mesh.token_version

  depends_on = [pveguest_file.namespace]
}
