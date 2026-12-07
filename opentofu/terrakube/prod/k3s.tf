module "k3s" {
  source = "../../modules/platform/k3s"

  servers              = local.k3s_servers
  initial_server       = "terrakube"
  k3s_artifact         = local.k3s_artifact
  cluster_network      = local.cluster_network
  snapshots_enabled    = false
  server_token         = trimspace(ephemeral.onepassword_item.k3s_server_token.password)
  server_token_version = 1
  registry_credentials = {
    username = "agoodkind"
    token    = ephemeral.onepassword_item.ghcr_pull_token.password
  }
  registry_credentials_version = 1
}
