module "k3s" {
  source = "../../modules/platform/k3s"

  servers        = local.k3s_servers
  initial_server = "terrakube"
  k3s_artifact = {
    version = "v1.37.2+k3s1"
    url     = "https://github.com/k3s-io/k3s/releases/download/v1.37.2%2Bk3s1/k3s"
    sha256  = "265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda"
  }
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
