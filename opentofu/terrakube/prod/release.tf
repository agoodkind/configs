# Install Terrakube and its supporting services on a dedicated K3s server.

locals {
  namespace        = "terrakube"
  manifest_path    = "/var/lib/rancher/k3s/server/manifests"
  chart_version    = "4.7.20"
  chart_file       = "terrakube-${local.chart_version}.tgz"
  dashboard_url    = "https://${local.dashboard.hostname}"
  dex_issuer       = "${local.dashboard_url}/dex"
  dex_client_id    = "terrakube"
  login_ports      = [10000, 10001]
  secret_revision  = "1"
  storage_endpoint = local.state_backend.endpoints.s3
  storage_region   = "us-east-1"
  storage_bucket   = "terrakube-artifacts"

  database = {
    service  = "terrakube-postgres"
    port     = 5432
    name     = "terrakube"
    user     = "terrakube"
    admin    = "postgres"
    loopback = "127.0.0.1"
  }

  images = {
    postgres = "docker.io/library/postgres:19.0-bookworm@sha256:f8b826440669ad283328d2ac8326682539eddd91867904ad5abf4ec19269d241"
    openldap = "ghcr.io/genesary/openldap:2.7.2-debian-13@sha256:7989cf799434d550060292db696c17323cee5aff894d63ef0c9c68218a82ce33"
    dex      = "ghcr.io/dexidp/dex:v2.46.1@sha256:65b72ca0f4b0bf6d4ada84ec21da8851782563404ac7b8f926923d27ceced9ab"
    nginx    = "docker.io/library/nginx:1.30.8-alpine@sha256:8eb04fe3b385090e9aa02961f77398ad09b6bf33ab07f6669a5bb7acce22c0d3"
  }

  chart_values = templatefile("${path.module}/files/values.yaml.tftpl", {
    hostname         = local.dashboard.hostname
    issuer           = local.dex_issuer
    dex_client_id    = local.dex_client_id
    admin_group      = local.admin_group
    database         = local.database
    storage_endpoint = local.storage_endpoint
    storage_region   = local.storage_region
    storage_bucket   = local.storage_bucket
    secret_revision  = local.secret_revision
  })
  proxy_config = templatefile("${path.module}/files/nginx.conf.tftpl", {
    dashboard = local.dashboard
    dns       = module.configuration.cluster_network.dns_address
    namespace = local.namespace
  })
  discovery = templatefile("${path.module}/files/terraform.json.tftpl", {
    dashboard_url = local.dashboard_url
    dex_issuer    = local.dex_issuer
    dex_client_id = local.dex_client_id
    login_ports   = local.login_ports
    tfe_v2_path   = "/remote/tfe/v2/"
  })
}

resource "pveguest_download" "chart" {
  node   = local.guest.node
  vmid   = module.vm.vmid
  kind   = "qemu"
  url    = "https://github.com/terrakube-io/terrakube-helm-chart/releases/download/terrakube-${local.chart_version}/${local.chart_file}"
  sha256 = "f042b74f634c499c5314859590e3963fd0cfa8c36433671d2435c1520cb239ab"
  fetch  = "guest"
  path   = "/var/lib/rancher/k3s/server/static/charts/${local.chart_file}"
  mode   = "0644"

  depends_on = [module.k3s]
}

resource "pveguest_file" "namespace" {
  node = local.guest.node
  vmid = module.vm.vmid
  kind = "qemu"
  path = "${local.manifest_path}/terrakube-namespace.yaml"
  content = templatefile("${path.module}/files/namespace.yaml.tftpl", {
    namespace = local.namespace
    dashboard = local.dashboard
  })

  depends_on = [module.k3s]
}

resource "pveguest_file" "database" {
  node = local.guest.node
  vmid = module.vm.vmid
  kind = "qemu"
  path = "${local.manifest_path}/terrakube-postgres.yaml"
  content = templatefile("${path.module}/files/database.yaml.tftpl", {
    namespace = local.namespace
    database  = local.database
    images    = local.images
    init_sql  = indent(4, trimspace(templatefile("${path.module}/files/database.sql.tftpl", { database = local.database })))
  })

  depends_on = [pveguest_file.secrets]
}

resource "pveguest_file" "workloads" {
  node = local.guest.node
  vmid = module.vm.vmid
  kind = "qemu"
  path = "${local.manifest_path}/terrakube-workloads.yaml"
  content = templatefile("${path.module}/files/workloads.yaml.tftpl", {
    images          = local.images
    ldap_root       = local.ldap_root
    namespace       = local.namespace
    dashboard_ipv6  = local.dashboard.ipv6
    proxy_config    = indent(4, local.proxy_config)
    discovery       = jsonencode(jsondecode(local.discovery))
    proxy_revision  = sha256(jsonencode([local.proxy_config, local.discovery]))
    secret_revision = local.secret_revision
  })

  depends_on = [pveguest_file.secrets]
}

resource "pveguest_file" "chart" {
  node = local.guest.node
  vmid = module.vm.vmid
  kind = "qemu"
  path = "${local.manifest_path}/terrakube-chart.yaml"
  content = templatefile("${path.module}/files/chart.yaml.tftpl", {
    chart_file    = local.chart_file
    chart_version = local.chart_version
    namespace     = local.namespace
    values        = indent(4, trimspace(local.chart_values))
  })

  depends_on = [pveguest_download.chart, pveguest_file.workloads, pveguest_file.database]
}
