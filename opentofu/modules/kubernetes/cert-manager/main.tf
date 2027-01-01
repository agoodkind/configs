# Kubernetes clusters install cert-manager once to reconcile certificate requests.

terraform {
  required_version = ">= 1.11"
  required_providers {
    helm = { source = "hashicorp/helm", version = ">= 3.3.0" }
  }
}

locals {
  cert_manager_release_name     = "cert-manager"
  cert_manager_chart_repository = "https://charts.jetstack.io"
  cert_manager_chart_name       = "cert-manager"
  cert_manager_chart_version    = "v1.22.0"
}

resource "helm_release" "cert_manager" {
  name             = local.cert_manager_release_name
  namespace        = local.cert_manager_release_name
  create_namespace = true
  repository       = local.cert_manager_chart_repository
  chart            = local.cert_manager_chart_name
  version          = local.cert_manager_chart_version
  atomic           = true
  wait             = true
  wait_for_jobs    = true
  timeout          = 600

  set = [{
    name  = "crds.enabled"
    value = "true"
  }]
}

output "namespace" {
  value = helm_release.cert_manager.namespace
}
