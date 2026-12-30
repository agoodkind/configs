# This file declares provider version requirements that modules/kubernetes/otel-agent uses to deploy OpenTelemetry Collector Helm releases.

terraform {
  required_version = ">= 1.11"
  required_providers {
    helm       = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
  }
}
