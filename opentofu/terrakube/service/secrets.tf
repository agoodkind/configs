# This file reads ephemeral OpenBao credentials and creates Kubernetes Secrets for terrakube/service.

locals {
  k8s_cluster_ca_path               = "terrakube/k8s-cluster-ca"
  k8s_deployer_token_path           = "terrakube/k8s-deployer-token"
  cloudflare_service_api_token_path = "terrakube/cloudflare-service-api-token"
  internal_secret_path              = "terrakube/internal-secret"
  pat_secret_path                   = "terrakube/pat-secret"
  postgres_admin_password_path      = "terrakube/postgres-admin-password"
  postgres_password_path            = "terrakube/postgres-password"
  valkey_password_path              = "terrakube/valkey-password"
  ldap_bind_password_path           = "terrakube/ldap-bind-password"
  login_password_hash_path          = "terrakube/login-password-hash"
  s3_access_key_path                = "terrakube/s3-access-key"
  s3_secret_key_path                = "terrakube/s3-secret-key"
  mesh_node_token_path              = "terrakube/mesh-node-token"
  secrets_oidc_client_secret_path   = "terrakube/secrets-oidc-client-secret"
  cloudflare_oidc_client_path       = "terrakube/cloudflare-oidc-client"
  lookup_default                    = null
  secret_revision                   = "5"
  secret_revision_number            = 5

  secret_names = toset([
    "cloudflare-mesh",
    "terrakube-api-secrets",
    "terrakube-executor-secrets",
    "terrakube-registry-secrets",
    "terrakube-postgres",
    "terrakube-valkey",
    "terrakube-dex",
    "terrakube-ldap",
  ])
}

ephemeral "vault_kv_secret_v2" "k8s_cluster_ca" {
  mount = local.secrets_kv_mount
  name  = local.k8s_cluster_ca_path
}

ephemeral "vault_kv_secret_v2" "k8s_deployer_token" {
  mount = local.secrets_kv_mount
  name  = local.k8s_deployer_token_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_service_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_service_api_token_path
}

ephemeral "vault_kv_secret_v2" "internal_secret" {
  mount = local.secrets_kv_mount
  name  = local.internal_secret_path
}

ephemeral "vault_kv_secret_v2" "pat_secret" {
  mount = local.secrets_kv_mount
  name  = local.pat_secret_path
}

ephemeral "vault_kv_secret_v2" "postgres_admin_password" {
  mount = local.secrets_kv_mount
  name  = local.postgres_admin_password_path
}

ephemeral "vault_kv_secret_v2" "postgres_password" {
  mount = local.secrets_kv_mount
  name  = local.postgres_password_path
}

ephemeral "vault_kv_secret_v2" "valkey_password" {
  mount = local.secrets_kv_mount
  name  = local.valkey_password_path
}

ephemeral "vault_kv_secret_v2" "ldap_bind_password" {
  mount = local.secrets_kv_mount
  name  = local.ldap_bind_password_path
}

ephemeral "vault_kv_secret_v2" "login_password_hash" {
  mount = local.secrets_kv_mount
  name  = local.login_password_hash_path
}

ephemeral "vault_kv_secret_v2" "s3_access_key" {
  mount = local.secrets_kv_mount
  name  = local.s3_access_key_path
}

ephemeral "vault_kv_secret_v2" "s3_secret_key" {
  mount = local.secrets_kv_mount
  name  = local.s3_secret_key_path
}

ephemeral "vault_kv_secret_v2" "mesh_node_token" {
  mount = local.secrets_kv_mount
  name  = local.mesh_node_token_path
}

ephemeral "vault_kv_secret_v2" "secrets_oidc_client_secret" {
  mount = local.secrets_kv_mount
  name  = local.secrets_oidc_client_secret_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_oidc_client" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_oidc_client_path
}

resource "kubernetes_secret_v1" "terrakube" {
  for_each = local.secret_names

  metadata {
    name      = each.key
    namespace = local.namespace
  }

  data_wo          = lookup(local.terrakube_secrets, each.key, local.lookup_default)
  data_wo_revision = local.secret_revision_number
}

locals {
  credentials = {
    internal_secret               = trimspace(tostring(ephemeral.vault_kv_secret_v2.internal_secret.data.value))
    pat_secret                    = trimspace(tostring(ephemeral.vault_kv_secret_v2.pat_secret.data.value))
    postgres_admin_password       = trimspace(tostring(ephemeral.vault_kv_secret_v2.postgres_admin_password.data.value))
    postgres_password             = trimspace(tostring(ephemeral.vault_kv_secret_v2.postgres_password.data.value))
    valkey_password               = trimspace(tostring(ephemeral.vault_kv_secret_v2.valkey_password.data.value))
    ldap_bind_password            = trimspace(tostring(ephemeral.vault_kv_secret_v2.ldap_bind_password.data.value))
    login_password_hash           = trimspace(tostring(ephemeral.vault_kv_secret_v2.login_password_hash.data.value))
    s3_access_key                 = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_access_key.data.value))
    s3_secret_key                 = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_secret_key.data.value))
    mesh_node_token               = trimspace(tostring(ephemeral.vault_kv_secret_v2.mesh_node_token.data.value))
    secrets_oidc_client_secret    = trimspace(tostring(ephemeral.vault_kv_secret_v2.secrets_oidc_client_secret.data.value))
    cloudflare_oidc_issuer        = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_oidc_client.data.issuer_url))
    cloudflare_oidc_client_id     = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_oidc_client.data.client_id))
    cloudflare_oidc_client_secret = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_oidc_client.data.client_secret))
  }

  signing_secret = base64encode(local.credentials.internal_secret)
  pat_secret     = base64encode(local.credentials.pat_secret)

  dex_configuration = templatefile("${path.module}/files/dex.yaml.tftpl", {
    issuer                        = local.dex_issuer
    client_id                     = local.dex_client_id
    secrets_client_id             = local.secrets_dex_client_id
    secrets_client_secret         = local.credentials.secrets_oidc_client_secret
    secrets_url                   = local.secrets_url
    dashboard_url                 = local.dashboard_url
    login_ports                   = local.login_ports
    cloudflare_oidc_issuer        = local.credentials.cloudflare_oidc_issuer
    cloudflare_oidc_client_id     = local.credentials.cloudflare_oidc_client_id
    cloudflare_oidc_client_secret = local.credentials.cloudflare_oidc_client_secret
    ldap_root                     = local.ldap_root
    ldap_admin                    = local.ldap_admin
    ldap_password                 = local.credentials.ldap_bind_password
  })

  api_storage_credentials = {
    AwsStorageAccessKey = local.credentials.s3_access_key
    AwsStorageSecretKey = local.credentials.s3_secret_key
  }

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
    cloudflare-mesh = {
      MESH_NODE_TOKEN = local.credentials.mesh_node_token
    }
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
