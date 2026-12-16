# This file defines Terrakube manifests, Helm chart settings, and service locals that terrakube/service installs on K3s.

resource "pveguest_file" "namespace" {
  node = local.terrakube.node
  vmid = local.terrakube.vmid
  kind = local.terrakube.kind
  path = "${local.manifest_path}/terrakube-namespace.yaml"
  content = templatefile("${path.module}/files/namespace.yaml.tftpl", {
    namespace = local.namespace
  })

  depends_on = [module.k3s]
}

resource "pveguest_file" "manifest" {
  for_each = local.manifests
  node     = local.terrakube.node
  vmid     = local.terrakube.vmid
  kind     = local.terrakube.kind
  path     = "${local.manifest_path}/${each.key}"
  content  = each.value

  depends_on = [pveguest_file.secret]
}

resource "pveguest_file" "chart" {
  node = local.terrakube.node
  vmid = local.terrakube.vmid
  kind = local.terrakube.kind
  path = "${local.manifest_path}/terrakube-chart.yaml"
  content = templatefile("${path.module}/files/chart.yaml.tftpl", {
    chart_repo    = local.chart_repo
    chart_name    = local.chart_name
    chart_version = local.chart_version
    namespace     = local.namespace
    values        = local.chart_values
  })

  depends_on = [pveguest_file.manifest]
}

locals {
  namespace          = "terrakube"
  manifest_path      = "/var/lib/rancher/k3s/server/manifests"
  chart_repo         = "https://terrakube-io.github.io/terrakube-helm-chart"
  chart_name         = "terrakube"
  chart_version      = "4.7.20"
  api_hostname       = module.terrakube_contracts.api_hostname
  dashboard_hostname = module.terrakube_contracts.dashboard_hostname
  hooks_hostname     = module.terrakube_contracts.hooks_hostname
  registry_hostname  = module.terrakube_contracts.registry_hostname
  dashboard_url      = "https://${local.dashboard_hostname}"
  registry_url       = "https://${local.registry_hostname}"
  dex_issuer         = "${local.dashboard_url}/dex"
  dex_client_id      = "terrakube"
  login_ports        = [10000, 10001]
  secret_revision    = "1"
  state_backend      = jsondecode(file("${path.root}/../../modules/contracts/state-backend.json"))
  storage_endpoint   = local.state_backend.endpoints.s3
  storage_region     = "us-east-1"
  storage_bucket     = local.state_backend.bucket

  ldap_root   = "dc=terrakube,dc=internal"
  ldap_user   = "cn=operator,ou=users,${local.ldap_root}"
  ldap_admin  = "cn=admin,${local.ldap_root}"
  admin_group = "TERRAKUBE_ADMIN"

  database = {
    service  = "terrakube-postgres"
    port     = 5432
    name     = "terrakube"
    user     = "terrakube"
    admin    = "postgres"
    loopback = "127.0.0.1"
  }

  images = {
    postgres    = "docker.io/library/postgres:19.0-bookworm@sha256:f8b826440669ad283328d2ac8326682539eddd91867904ad5abf4ec19269d241"
    openldap    = "ghcr.io/genesary/openldap:2.7.2-debian-13@sha256:7989cf799434d550060292db696c17323cee5aff894d63ef0c9c68218a82ce33"
    dex         = "ghcr.io/dexidp/dex:v2.46.1@sha256:65b72ca0f4b0bf6d4ada84ec21da8851782563404ac7b8f926923d27ceced9ab"
    nginx       = "docker.io/library/nginx:1.31.11-alpine@sha256:25a0ee122bb000ec1286aa01f6dd34c8e01fb1a2c730e723398c513093cdc2c8"
    valkey      = "docker.io/valkey/valkey:9.2.1@sha256:1b0f8bddc9e92cfb06880738844dcfab84133c7b6a4825f5379cfcd7b8d53c70"
    cloudflared = "docker.io/cloudflare/cloudflared:2026.12.0@sha256:cfe98613e211b393c5dd7dfd7adc4d302a16d87d7601b5f193edf343cc1e0254"
  }

  valkey_tag = trimprefix(local.images.valkey, "docker.io/valkey/valkey:")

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

  terrakube_api_extra_secrets = {
    InternalSecret         = local.signing_secret
    PatSecret              = local.pat_secret
    DexClientId            = local.dex_client_id
    TerrakubeRedisPassword = local.credentials.valkey_password
    DatasourcePassword     = local.credentials.postgres_password
  }

  terrakube_registry_extra_secrets = {
    InternalSecret = local.signing_secret
    PatSecret      = local.pat_secret
    AppClientId    = local.dex_client_id
  }

  terrakube_other_secrets = {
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

  chart_values = indent(4, trimspace(templatefile("${path.module}/files/values.yaml.tftpl", {
    api_hostname       = local.api_hostname
    dashboard_hostname = local.dashboard_hostname
    registry_hostname  = local.registry_hostname
    issuer             = local.dex_issuer
    dex_client_id      = local.dex_client_id
    admin_group        = local.admin_group
    database           = local.database
    storage_endpoint   = local.storage_endpoint
    storage_region     = local.storage_region
    storage_bucket     = local.storage_bucket
    secret_revision    = local.secret_revision
    valkey_tag         = local.valkey_tag
  })))

  api_origin              = "http://terrakube-api-service.${local.namespace}.svc.cluster.local:8080"
  registry_origin         = "http://terrakube-registry-service.${local.namespace}.svc.cluster.local:8075"
  dex_origin              = "http://terrakube-dex.${local.namespace}.svc.cluster.local:5556"
  ui_origin               = "http://terrakube-ui-service.${local.namespace}.svc.cluster.local:8080"
  api_route_match_pattern = "~ ^/(access-token|admin/v1|api|app|callback|context|graphql|importer|logs|migrate|notification|oauth|pat|policy|proxy|registry/v1|remote|terraform/index\\.json|tfoutput|tfstate|tofu|v3/api-docs|vcs|version|\\.well-known)(/|$)"
  api_route_match         = local.api_route_match_pattern
  terraform_route_match   = "/terraform/"

  proxy_servers = [
    {
      name      = "dashboard"
      port      = 8080
      hostname  = local.dashboard_hostname
      discovery = false
      routes = [
        { match = "~ ^/dex(/|$)", origin = local.dex_origin },
      ]
      default_origin = local.ui_origin
    },
    {
      name      = "hooks"
      port      = 8081
      hostname  = local.hooks_hostname
      discovery = false
      routes = [
        { match = "~ ^/webhook/v1/", origin = local.api_origin },
      ]
      default_origin = null
    },
    {
      name      = "api"
      port      = 8082
      hostname  = local.api_hostname
      discovery = true
      routes = [
        { match = local.api_route_match, origin = local.api_origin },
      ]
      default_origin = null
    },
    {
      name      = "registry"
      port      = 8083
      hostname  = local.registry_hostname
      discovery = true
      routes = [
        { match = "/registry/v1/", origin = local.api_origin },
        { match = local.terraform_route_match, origin = local.registry_origin },
      ]
      default_origin = null
    },
  ]

  raw_proxy_config = templatefile("${path.module}/files/nginx.conf.tftpl", {
    dns     = local.cluster_network.dns_address
    servers = local.proxy_servers
  })

  raw_discovery = templatefile("${path.module}/files/terraform.json.tftpl", {
    registry_url  = local.registry_url
    dex_issuer    = local.dex_issuer
    dex_client_id = local.dex_client_id
    login_ports   = local.login_ports
    tfe_v2_path   = "/remote/tfe/v2/"
  })

  proxy_config   = indent(4, local.raw_proxy_config)
  discovery      = jsonencode(jsondecode(local.raw_discovery))
  proxy_revision = sha256(jsonencode([local.raw_proxy_config, local.raw_discovery]))

  init_sql = indent(4, trimspace(templatefile("${path.module}/files/database.sql.tftpl", {
    database = local.database
  })))

  manifests = {
    "terrakube-postgres-service.yaml" = templatefile("${path.module}/files/database-service.yaml.tftpl", {
      namespace = local.namespace
      database  = local.database
    })
    "terrakube-postgres-init.yaml" = templatefile("${path.module}/files/database-init.yaml.tftpl", {
      namespace = local.namespace
      init_sql  = local.init_sql
    })
    "terrakube-postgres-statefulset.yaml" = templatefile("${path.module}/files/database-statefulset.yaml.tftpl", {
      namespace = local.namespace
      database  = local.database
      images    = local.images
    })
    "terrakube-openldap-service.yaml" = templatefile("${path.module}/files/openldap-service.yaml.tftpl", {
      namespace = local.namespace
    })
    "terrakube-openldap-deployment.yaml" = templatefile("${path.module}/files/openldap-deployment.yaml.tftpl", {
      namespace       = local.namespace
      images          = local.images
      ldap_root       = local.ldap_root
      secret_revision = local.secret_revision
    })
    "terrakube-dex-service.yaml" = templatefile("${path.module}/files/dex-service.yaml.tftpl", {
      namespace = local.namespace
    })
    "terrakube-dex-deployment.yaml" = templatefile("${path.module}/files/dex-deployment.yaml.tftpl", {
      namespace       = local.namespace
      images          = local.images
      secret_revision = local.secret_revision
    })
    "terrakube-proxy-configmap.yaml" = templatefile("${path.module}/files/proxy-configmap.yaml.tftpl", {
      namespace    = local.namespace
      proxy_config = local.proxy_config
      discovery    = local.discovery
    })
    "terrakube-proxy-service.yaml" = templatefile("${path.module}/files/proxy-service.yaml.tftpl", {
      namespace = local.namespace
      servers   = local.proxy_servers
    })
    "terrakube-proxy-deployment.yaml" = templatefile("${path.module}/files/proxy-deployment.yaml.tftpl", {
      namespace       = local.namespace
      images          = local.images
      proxy_revision  = local.proxy_revision
      secret_revision = local.secret_revision
      servers         = local.proxy_servers
    })
  }
}
