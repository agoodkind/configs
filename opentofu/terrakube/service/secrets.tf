ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "api-token"
}

ephemeral "onepassword_item" "k3s_server_token" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "k3s-server-token"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "internal_secret" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "internal-secret"
}

ephemeral "onepassword_item" "pat_secret" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "pat-secret"
}

ephemeral "onepassword_item" "postgres_admin_password" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "postgres-admin-password"
}

ephemeral "onepassword_item" "postgres_password" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "postgres-password"
}

ephemeral "onepassword_item" "valkey_password" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "valkey-password"
}

ephemeral "onepassword_item" "ldap_bind_password" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "ldap-bind-password"
}

ephemeral "onepassword_item" "login_password_hash" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "login-password-hash"
}

ephemeral "onepassword_item" "s3_access_key" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "s3-access-key"
}

ephemeral "onepassword_item" "s3_secret_key" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "s3-secret-key"
}

ephemeral "onepassword_item" "cloudflared_tunnel_token" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "cloudflared-tunnel-token"
}

ephemeral "onepassword_item" "cluster_admin_client_certificate" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "cluster-admin-client-certificate"
}

ephemeral "onepassword_item" "cluster_admin_client_key" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "cluster-admin-client-key"
}

ephemeral "onepassword_item" "mesh_node_token" {
  vault = module.contracts.onepassword_vaults.terrakube
  title = "mesh-node-token"
}

resource "pveguest_file" "secret" {
  for_each = local.secret_names
  node     = local.terrakube.node
  vmid     = local.terrakube.vmid
  kind     = local.terrakube.kind
  path     = "${local.manifest_path}/terrakube-secret-${each.key}.yaml"
  mode     = "0600"
  content_wo = templatefile("${path.module}/files/secret.yaml.tftpl", {
    name      = each.key
    namespace = local.namespace
    values    = local.terrakube_secrets[each.key]
  })
  content_wo_version = tonumber(local.secret_revision)

  depends_on = [pveguest_file.namespace]
}
