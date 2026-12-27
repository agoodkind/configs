# This file looks up 1Password vault terrakube by name, reads ephemeral credentials, and creates Kubernetes Secrets for terrakube/service.

locals {
  terrakube_vault_name               = "terrakube"
  k8s_cluster_ca_title               = "k8s-cluster-ca"
  k8s_deployer_token_title           = "k8s-deployer-token"
  cloudflare_service_api_token_title = "cloudflare-service-api-token"
  mesh_node_token_title              = "mesh-node-token"
  secrets_oidc_client_secret_title   = "secrets-oidc-client-secret"
  lookup_default                     = null
  secret_revision                    = "3"
  secret_revision_number             = 3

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

data "onepassword_vault" "terrakube" {
  name = local.terrakube_vault_name
}

ephemeral "onepassword_item" "k8s_cluster_ca" {
  vault = data.onepassword_vault.terrakube.uuid
  title = local.k8s_cluster_ca_title
}

ephemeral "onepassword_item" "k8s_deployer_token" {
  vault = data.onepassword_vault.terrakube.uuid
  title = local.k8s_deployer_token_title
}

ephemeral "onepassword_item" "cloudflare_service_api_token" {
  vault = data.onepassword_vault.terrakube.uuid
  title = local.cloudflare_service_api_token_title
}

ephemeral "onepassword_item" "internal_secret" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "internal-secret"
}

ephemeral "onepassword_item" "pat_secret" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "pat-secret"
}

ephemeral "onepassword_item" "postgres_admin_password" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "postgres-admin-password"
}

ephemeral "onepassword_item" "postgres_password" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "postgres-password"
}

ephemeral "onepassword_item" "valkey_password" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "valkey-password"
}

ephemeral "onepassword_item" "ldap_bind_password" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "ldap-bind-password"
}

ephemeral "onepassword_item" "login_password_hash" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "login-password-hash"
}

ephemeral "onepassword_item" "s3_access_key" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "s3-access-key"
}

ephemeral "onepassword_item" "s3_secret_key" {
  vault = data.onepassword_vault.terrakube.uuid
  title = "s3-secret-key"
}

ephemeral "onepassword_item" "mesh_node_token" {
  vault = data.onepassword_vault.terrakube.uuid
  title = local.mesh_node_token_title
}

ephemeral "onepassword_item" "secrets_oidc_client_secret" {
  vault = data.onepassword_vault.terrakube.uuid
  title = local.secrets_oidc_client_secret_title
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
    internal_secret            = trimspace(ephemeral.onepassword_item.internal_secret.password)
    pat_secret                 = trimspace(ephemeral.onepassword_item.pat_secret.password)
    postgres_admin_password    = trimspace(ephemeral.onepassword_item.postgres_admin_password.password)
    postgres_password          = trimspace(ephemeral.onepassword_item.postgres_password.password)
    valkey_password            = trimspace(ephemeral.onepassword_item.valkey_password.password)
    ldap_bind_password         = trimspace(ephemeral.onepassword_item.ldap_bind_password.password)
    login_password_hash        = trimspace(ephemeral.onepassword_item.login_password_hash.password)
    s3_access_key              = trimspace(ephemeral.onepassword_item.s3_access_key.password)
    s3_secret_key              = trimspace(ephemeral.onepassword_item.s3_secret_key.password)
    mesh_node_token            = trimspace(ephemeral.onepassword_item.mesh_node_token.password)
    secrets_oidc_client_secret = trimspace(ephemeral.onepassword_item.secrets_oidc_client_secret.password)
  }

  signing_secret = base64encode(local.credentials.internal_secret)
  pat_secret     = base64encode(local.credentials.pat_secret)

  dex_configuration = templatefile("${path.module}/files/dex.yaml.tftpl", {
    issuer                = local.dex_issuer
    client_id             = local.dex_client_id
    secrets_client_id     = local.secrets_dex_client_id
    secrets_client_secret = local.credentials.secrets_oidc_client_secret
    secrets_url           = local.secrets_url
    dashboard_url         = local.dashboard_url
    login_ports           = local.login_ports
    ldap_root             = local.ldap_root
    ldap_admin            = local.ldap_admin
    ldap_password         = local.credentials.ldap_bind_password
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
