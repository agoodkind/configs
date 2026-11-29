terraform {
  required_version = ">= 1.11"
  required_providers {
    kubernetes = { source = "hashicorp/kubernetes", version = "3.3.0" }
  }
}

resource "kubernetes_secret_v1" "this" {
  metadata {
    name        = var.metadata.name
    namespace   = var.metadata.namespace
    labels      = var.metadata.labels
    annotations = var.metadata.annotations
  }

  type             = var.type
  data_wo          = var.data
  data_wo_revision = var.revision
}
