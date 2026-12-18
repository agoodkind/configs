# This file deploys 1Password Connect for Terrakube executors to read workspace secrets inside K3s.

variable "connect_credentials_base64" {
  type        = string
  description = "Base64 encoding of 1password-credentials.json from Terrakube."
  sensitive   = true
  ephemeral   = true
}

locals {
  connect_chart_repo    = "https://1password.github.io/connect-helm-charts/"
  connect_chart_name    = "connect"
  connect_chart_version = "2.4.4"
  connect_name          = "onepassword-connect"
  connect_api_port      = 8080
  connect_file          = "1password-credentials.json"
}

resource "kubernetes_secret_v1" "connect" {
  metadata {
    name      = "connect-credentials"
    namespace = local.namespace
  }

  data_wo = {
    (local.connect_file) = base64decode(var.connect_credentials_base64)
  }
  data_wo_revision = module.terrakube_contracts.connect_credentials_version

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

  values = [yamlencode({
    connect = {
      create          = true
      applicationName = local.connect_name
      serviceType     = "ClusterIP"
      credentialsName = one(kubernetes_secret_v1.connect.metadata).name
      credentialsKey  = local.connect_file
      api             = { httpPort = local.connect_api_port }
      podAnnotations = {
        "connect.goodkind.io/credentials-version" = tostring(module.terrakube_contracts.connect_credentials_version)
      }
    }
    operator = { create = false }
  })]

  depends_on = [kubernetes_network_policy_v1.connect]
}
