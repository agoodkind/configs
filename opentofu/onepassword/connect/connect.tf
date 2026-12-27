# This file defines Kubernetes Secret and Helm release resources that onepassword/connect deploys inside namespace onepassword-connect.

locals {
  k8s_api_endpoint        = "https://control-k8s.vmnet.collingwood.goodkind.io:6443"
  namespace               = "onepassword-connect"
  connect_release_name    = "onepassword-connect"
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
  connect_skip_crds       = true
  connect_revision_key    = "connect.goodkind.io/credentials-version"
}

resource "kubernetes_secret_v1" "connect_credentials" {
  metadata {
    name      = local.connect_secret_name
    namespace = local.namespace
  }

  data_wo          = local.connect_secret_values
  data_wo_revision = local.connect_secret_revision
}

resource "helm_release" "connect" {
  name       = local.connect_release_name
  namespace  = local.namespace
  repository = local.connect_chart_repo
  chart      = local.connect_chart_name
  version    = local.connect_chart_version
  skip_crds  = local.connect_skip_crds
  values     = local.connect_helm_values

  depends_on = [kubernetes_secret_v1.connect_credentials]
}
