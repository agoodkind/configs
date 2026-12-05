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

  # OpenTofu reads service URLs and sign-in settings from Terraform discovery.
  login_ports = [10000, 10001]
  discovery = jsondecode(templatefile("${path.module}/files/terraform.json.tftpl", {
    dashboard_url = local.dashboard_url
    dex_issuer    = local.dex_issuer
    dex_client_id = local.dex_client_id
    login_ports   = local.login_ports
    tfe_v2_path   = "/remote/tfe/v2/"
  }))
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
  chart_manifest = templatefile("${path.module}/files/chart.yaml.tftpl", {
    chart_file    = local.chart_file
    chart_version = local.chart_version
    namespace     = local.namespace
    values        = indent(4, trimspace(local.chart_values))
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
  content = templatefile("${path.module}/files/namespace.yaml.tftpl", {
    namespace           = local.namespace
    executor_config_map = module.configuration.executor_connection_config_map
    storage_connection  = local.storage_connection
    dashboard_dns = indent(4, trimspace(templatefile("${path.module}/files/dashboard.server.tftpl", {
      dashboard = module.configuration.dashboard
    })))
  })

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
