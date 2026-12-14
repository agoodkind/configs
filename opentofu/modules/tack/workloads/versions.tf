# This file defines OpenTofu and provider version constraints that Tack deployment workspaces use to install Kubernetes workloads with compatible Helm and Kubernetes providers.

terraform {
  required_version = ">= 1.11"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = ">= 3.3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 3.6.0"
    }
  }
}
