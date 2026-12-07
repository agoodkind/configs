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
