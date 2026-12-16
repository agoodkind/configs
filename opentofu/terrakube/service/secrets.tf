# This file reads ephemeral 1Password items and renders Kubernetes secret manifests that terrakube/service installs on K3s.

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults.proxmox_vp6670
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

locals {
  secret_revision = "1"

  credentials = {
    internal_secret         = trimspace(ephemeral.onepassword_item.internal_secret.password)
    pat_secret              = trimspace(ephemeral.onepassword_item.pat_secret.password)
    postgres_admin_password = trimspace(ephemeral.onepassword_item.postgres_admin_password.password)
    postgres_password       = trimspace(ephemeral.onepassword_item.postgres_password.password)
    valkey_password         = trimspace(ephemeral.onepassword_item.valkey_password.password)
    ldap_bind_password      = trimspace(ephemeral.onepassword_item.ldap_bind_password.password)
    login_password_hash     = trimspace(ephemeral.onepassword_item.login_password_hash.password)
    s3_access_key           = trimspace(ephemeral.onepassword_item.s3_access_key.password)
    s3_secret_key           = trimspace(ephemeral.onepassword_item.s3_secret_key.password)
  }

  signing_secret = base64encode(local.credentials.internal_secret)
  pat_secret     = base64encode(local.credentials.pat_secret)

  dex_configuration = templatefile("${path.module}/files/dex.yaml.tftpl", {
    issuer        = local.dex_issuer
    client_id     = local.dex_client_id
    dashboard_url = local.dashboard_url
    login_ports   = local.login_ports
    ldap_root     = local.ldap_root
    ldap_admin    = local.ldap_admin
    ldap_password = local.credentials.ldap_bind_password
  })

  api_storage_credentials = {
    AwsStorageAccessKey = local.credentials.s3_access_key
    AwsStorageSecretKey = local.credentials.s3_secret_key
  }

  secret_names = toset([
    "terrakube-api-secrets",
    "terrakube-executor-secrets",
    "terrakube-registry-secrets",
    "terrakube-postgres",
    "terrakube-valkey",
    "terrakube-dex",
    "terrakube-ldap",
  ])

  api_secret_values = {
    InternalSecret         = local.signing_secret
    PatSecret              = local.pat_secret
    DexClientId            = local.dex_client_id
    TerrakubeRedisPassword = local.credentials.valkey_password
    DatasourcePassword     = local.credentials.postgres_password
  }

  registry_secret_values = {
    InternalSecret = local.signing_secret
    PatSecret      = local.pat_secret
    AppClientId    = local.dex_client_id
  }

  base_terrakube_secrets = {
    terrakube-executor-secrets = {
      InternalSecret              = local.signing_secret
      TerrakubeRedisPassword      = local.credentials.valkey_password
      AwsTerraformStateAccessKey  = local.credentials.s3_access_key
      AwsTerraformStateSecretKey  = local.credentials.s3_secret_key
      AwsTerraformOutputAccessKey = local.credentials.s3_access_key
      AwsTerraformOutputSecretKey = local.credentials.s3_secret_key
    }
    terrakube-postgres = {
      admin-password = local.credentials.postgres_admin_password
      app-password   = local.credentials.postgres_password
    }
    terrakube-valkey = { default = local.credentials.valkey_password }
    terrakube-dex    = { "config.yaml" = local.dex_configuration }
    terrakube-ldap = {
      password = local.credentials.ldap_bind_password
      "local.ldif" = templatefile("${path.module}/files/local.ldif.tftpl", {
        root          = local.ldap_root
        user          = local.ldap_user
        group         = local.admin_group
        email         = base64encode(module.contracts.cloudflare_owner_email)
        password_hash = base64encode(local.credentials.login_password_hash)
      })
    }
  }
}
