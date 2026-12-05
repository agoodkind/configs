terraform {
  required_version = ">= 1.11"
  required_providers {
    helm = { source = "hashicorp/helm", version = "3.1.1" }
  }
}

locals {
  chart_values = {
    existingConfigSecret    = var.config_secret.name
    existingConfigSecretKey = var.config_secret.key
    nodeSelector            = { "topology.kubernetes.io/region" = var.region }
    tolerations             = [{ operator = "Exists" }]
    node = {
      kubeletDir   = var.kubelet_directory
      nodeSelector = { "topology.kubernetes.io/region" = var.region }
      tolerations  = [{ operator = "Exists" }]
    }
    storageClass = [{
      name              = var.storage_class_name
      storage           = var.datastore_id
      fstype            = var.filesystem
      reclaimPolicy     = "Retain"
      volumeBindingMode = "WaitForFirstConsumer"
      allowedTopologies = [{
        matchLabelExpressions = [
          { key = "topology.kubernetes.io/region", values = [var.region] },
          { key = "topology.kubernetes.io/zone", values = sort(tolist(var.zones)) },
        ]
      }]
    }]
  }
}

resource "helm_release" "driver" {
  name             = var.release_name
  namespace        = var.namespace
  repository       = "oci://ghcr.io/sergelogvinov/charts"
  chart            = "proxmox-csi-plugin"
  version          = "0.5.16"
  create_namespace = false
  wait             = true
  wait_for_jobs    = true
  timeout          = 600
  lint             = true
  values           = [yamlencode(local.chart_values)]
}
