# This file deploys 1Password Connect for Terrakube executors to read workspace secrets inside K3s.

locals {
  connect_chart_repo    = "https://1password.github.io/connect-helm-charts/"
  connect_chart_name    = "connect"
  connect_chart_version = "2.4.4"
  connect_name          = "onepassword-connect"
  connect_api_port      = 8080
  connect_file          = "1password-credentials.json"
  connect_revision      = 1
  connect_revision_key  = "connect.goodkind.io/credentials-version"
  connect_service_type  = "ClusterIP"
  connect_enabled       = true
  operator_enabled      = false
}

ephemeral "onepassword_item" "connect_credentials" {
  vault = local.terrakube_vault_id
  title = "connect-server-credentials"
}

resource "kubernetes_secret_v1" "connect" {
  metadata {
    name      = "connect-credentials"
    namespace = local.namespace
  }

  data_wo          = local.connect_secret_data
  data_wo_revision = local.connect_revision

  depends_on = [pveguest_file.namespace]
}

resource "kubernetes_network_policy_v1" "connect" {
  metadata {
    name      = local.connect_name
    namespace = local.namespace
  }

  spec {
    pod_selector {
      match_labels = { app = local.connect_name }
    }
    policy_types = ["Ingress"]

    ingress {
      from {
        pod_selector {
          match_labels = {
            "app.kubernetes.io/component" = "terrakube-executor"
            "app.kubernetes.io/instance"  = local.namespace
          }
        }
      }
      ports {
        protocol = "TCP"
        port     = local.connect_api_port
      }
    }
  }

  depends_on = [pveguest_file.namespace]
}

resource "helm_release" "connect" {
  name       = "onepassword"
  namespace  = local.namespace
  repository = local.connect_chart_repo
  chart      = local.connect_chart_name
  version    = local.connect_chart_version
  atomic     = true
  wait       = true

  values = [local.connect_chart_values]

  depends_on = [kubernetes_network_policy_v1.connect]
}
