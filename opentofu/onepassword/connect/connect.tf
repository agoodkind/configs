# This file defines namespace, credentials Secret, and K3s HelmChart manifests that onepassword/connect installs on VM 129.

locals {
  namespace               = "onepassword-connect"
  manifest_path           = "/var/lib/rancher/k3s/server/manifests"
  manifest_path_format    = "%s/%s"
  namespace_manifest_file = "onepassword-connect-namespace.yaml"
  secret_manifest_file    = "onepassword-connect-secret.yaml"
  chart_manifest_file     = "onepassword-connect-chart.yaml"
  manifest_secret_mode    = "0600"
  connect_chart_repo      = "https://1password.github.io/connect-helm-charts/"
  connect_chart_name      = "connect"
  connect_chart_version   = "2.4.4"
  connect_app_name        = "onepassword-connect"
  connect_secret_name     = "connect-credentials"
  connect_secret_file     = "1password-credentials.json"
  connect_secret_revision = 1
  connect_api_port        = 8080
  connect_service_type    = "ClusterIP"
  connect_enabled         = true
  connect_operator_enable = false
  connect_revision_key    = "connect.goodkind.io/credentials-version"
  connect_values_indent   = 4
}

resource "pveguest_file" "namespace" {
  node = local.connect_guest.node
  vmid = local.connect_guest.vmid
  kind = local.connect_guest.kind
  path = local.namespace_manifest_path
  content = templatefile("${path.module}/files/namespace.yaml.tftpl", {
    namespace = local.namespace
  })

  depends_on = [module.k3s]
}

resource "pveguest_file" "secret" {
  node = local.connect_guest.node
  vmid = local.connect_guest.vmid
  kind = local.connect_guest.kind
  path = local.secret_manifest_path
  mode = local.manifest_secret_mode
  content_wo = templatefile("${path.module}/files/secret.yaml.tftpl", {
    name      = local.connect_secret_name
    namespace = local.namespace
    values    = local.connect_secret_values
  })
  content_wo_version = local.connect_secret_revision

  depends_on = [pveguest_file.namespace]
}

resource "pveguest_file" "chart" {
  node = local.connect_guest.node
  vmid = local.connect_guest.vmid
  kind = local.connect_guest.kind
  path = local.chart_manifest_path
  content = templatefile("${path.module}/files/chart.yaml.tftpl", {
    chart_repo    = local.connect_chart_repo
    chart_name    = local.connect_chart_name
    chart_version = local.connect_chart_version
    namespace     = local.namespace
    values        = local.connect_chart_values
  })

  depends_on = [pveguest_file.secret]
}
