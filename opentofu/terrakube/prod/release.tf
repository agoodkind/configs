resource "pveguest_download" "chart" {
  node   = local.terrakube.node
  vmid   = local.terrakube.vmid
  kind   = local.terrakube.kind
  url    = "https://github.com/terrakube-io/terrakube-helm-chart/releases/download/terrakube-${local.chart_version}/${local.chart_file}"
  sha256 = "f042b74f634c499c5314859590e3963fd0cfa8c36433671d2435c1520cb239ab"
  fetch  = "guest"
  path   = "/var/lib/rancher/k3s/server/static/charts/${local.chart_file}"
  mode   = "0644"

  depends_on = [module.k3s]
}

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

resource "pveguest_file" "database_service" {
  node = local.terrakube.node
  vmid = local.terrakube.vmid
  kind = local.terrakube.kind
  path = "${local.manifest_path}/terrakube-postgres-service.yaml"
  content = templatefile("${path.module}/files/database-service.yaml.tftpl", {
    namespace = local.namespace
    database  = local.database
  })

  depends_on = [pveguest_file.secrets]
}

resource "pveguest_file" "database_init" {
  node = local.terrakube.node
  vmid = local.terrakube.vmid
  kind = local.terrakube.kind
  path = "${local.manifest_path}/terrakube-postgres-init.yaml"
  content = templatefile("${path.module}/files/database-init.yaml.tftpl", {
    namespace = local.namespace
    init_sql  = local.init_sql
  })

  depends_on = [pveguest_file.secrets]
}

resource "pveguest_file" "database_statefulset" {
  node = local.terrakube.node
  vmid = local.terrakube.vmid
  kind = local.terrakube.kind
  path = "${local.manifest_path}/terrakube-postgres-statefulset.yaml"
  content = templatefile("${path.module}/files/database-statefulset.yaml.tftpl", {
    namespace = local.namespace
    database  = local.database
    images    = local.images
  })

  depends_on = [pveguest_file.database_service, pveguest_file.database_init]
}

resource "pveguest_file" "workloads" {
  node = local.terrakube.node
  vmid = local.terrakube.vmid
  kind = local.terrakube.kind
  path = "${local.manifest_path}/terrakube-workloads.yaml"
  content = templatefile("${path.module}/files/workloads.yaml.tftpl", {
    images          = local.images
    ldap_root       = local.ldap_root
    namespace       = local.namespace
    proxy_config    = local.proxy_config
    discovery       = local.discovery
    proxy_revision  = local.proxy_revision
    secret_revision = local.secret_revision
  })

  depends_on = [pveguest_file.secrets]
}

resource "pveguest_file" "chart" {
  node = local.terrakube.node
  vmid = local.terrakube.vmid
  kind = local.terrakube.kind
  path = "${local.manifest_path}/terrakube-chart.yaml"
  content = templatefile("${path.module}/files/chart.yaml.tftpl", {
    chart_file    = local.chart_file
    chart_version = local.chart_version
    namespace     = local.namespace
    values        = local.chart_values
  })

  depends_on = [
    pveguest_download.chart,
    pveguest_file.workloads,
    pveguest_file.database_statefulset,
  ]
}
