# K3s installs Terrakube from a Helm chart and runs its supporting services in one
# namespace.

locals {
  namespace     = module.configuration.namespace
  manifest_path = "/var/lib/rancher/k3s/server/manifests"
  chart_version = module.configuration.chart.version
  chart_file    = "terrakube-${local.chart_version}.tgz"
  dashboard_url = module.configuration.dashboard.url
  dex_issuer    = "${local.dashboard_url}/dex"
  dex_client_id = "terrakube"
  database = {
    service = "terrakube-postgres"
    name    = "terrakube"
    user    = "terrakube"
    port    = 5432
  }
  storage_connection = {
    AwsEndpoint       = var.terrakube_artifact_storage.endpoint
    AwsEndpointRegion = var.terrakube_artifact_storage.region
  }
  storage_environment = [for name, value in local.storage_connection : { name = name, value = value }]

  tfe_v2_path = "/remote/tfe/v2/"
  discovery = {
    "login.v1" = {
      client      = local.dex_client_id
      grant_types = ["authz_code", "openid", "profile", "email", "offline_access", "groups"]
      authz       = "${local.dex_issuer}/auth?scope=openid+profile+email+offline_access+groups"
      token       = "${local.dex_issuer}/token"
      ports       = [10000, 10001]
    }
    "state.v2"     = "/remote/state/v2/"
    "tfe.v2"       = local.tfe_v2_path
    "tfe.v2.1"     = local.tfe_v2_path
    "modules.v1"   = "${local.dashboard_url}/terraform/modules/v1/"
    "providers.v1" = "${local.dashboard_url}/terraform/providers/v1/"
  }
  chart_values = templatefile("${path.module}/files/values.yaml.tftpl", {
    valkey_image_tag    = module.configuration.valkey_image_tag
    executor_image      = module.configuration.executor_image
    hostname            = module.configuration.dashboard.hostname
    issuer              = local.dex_issuer
    dex_client_id       = local.dex_client_id
    admin_group         = local.admin_group
    database            = local.database
    storage_environment = local.storage_environment
    storage             = var.terrakube_artifact_storage
    secret_revision     = tostring(var.terrakube_credentials_version)
  })
  proxy_configuration = templatefile("${path.module}/files/nginx.conf.tftpl", {
    dashboard = module.configuration.dashboard
    webhook   = module.configuration.webhook
    dns       = module.configuration.k3s_network.dns_address
    namespace = local.namespace
  })
  workloads = templatefile("${path.module}/files/workloads.yaml.tftpl", {
    images         = module.configuration.workload_images
    ldap_root      = local.ldap_root
    database       = local.database
    namespace      = local.namespace
    dashboard_ipv6 = module.configuration.dashboard.ipv6
    proxy_config   = indent(4, local.proxy_configuration)
    discovery      = jsonencode(local.discovery)
    proxy_revision = sha256(jsonencode({
      configuration = local.proxy_configuration
      discovery     = local.discovery
    }))
    secret_revision = tostring(var.terrakube_credentials_version)
  })
  chart_manifest = yamlencode({
    apiVersion = "helm.cattle.io/v1"
    kind       = "HelmChart"
    metadata   = { name = "terrakube", namespace = "kube-system" }
    spec = {
      chart           = "https://%%{KUBERNETES_API}%/static/charts/${local.chart_file}"
      targetNamespace = local.namespace
      version         = local.chart_version
      failurePolicy   = "abort"
      valuesContent   = local.chart_values
    }
  })
}

resource "pveguest_download" "chart" {
  node   = local.guest.node
  vmid   = module.vm.vmid
  kind   = module.configuration.network.kind
  url    = "https://github.com/terrakube-io/terrakube-helm-chart/releases/download/terrakube-${local.chart_version}/${local.chart_file}"
  sha256 = module.configuration.chart.sha256
  fetch  = "guest"
  path   = "/var/lib/rancher/k3s/server/static/charts/${local.chart_file}"
  mode   = "0644"

  depends_on = [module.k3s]
}

resource "pveguest_file" "namespace" {
  node = local.guest.node
  vmid = module.vm.vmid
  kind = module.configuration.network.kind
  path = "${local.manifest_path}/terrakube-namespace.yaml"
  content = join("---\n", [
    yamlencode({ apiVersion = "v1", kind = "Namespace", metadata = { name = local.namespace } }),
    yamlencode({
      apiVersion = "v1"
      kind       = "ConfigMap"
      metadata   = { name = module.configuration.executor_connection_config_map, namespace = local.namespace }
      data       = local.storage_connection
    }),
    yamlencode({
      apiVersion = "v1"
      kind       = "ConfigMap"
      metadata   = { name = "coredns-custom", namespace = "kube-system" }
      data = {
        "terrakube.server" = <<-CORE
          ${module.configuration.dashboard.hostname}:53 {
            hosts {
              ${module.configuration.dashboard.ipv6} ${module.configuration.dashboard.hostname}
            }
          }
        CORE
      }
    }),
  ])

  depends_on = [module.k3s]
}

resource "pveguest_file" "workloads" {
  node    = local.guest.node
  vmid    = module.vm.vmid
  kind    = module.configuration.network.kind
  path    = "${local.manifest_path}/terrakube-workloads.yaml"
  content = local.workloads

  depends_on = [pveguest_file.secrets]
}

resource "pveguest_file" "chart" {
  node    = local.guest.node
  vmid    = module.vm.vmid
  kind    = module.configuration.network.kind
  path    = "${local.manifest_path}/terrakube-chart.yaml"
  content = local.chart_manifest

  depends_on = [pveguest_download.chart, pveguest_file.workloads]
}
