# This file defines OpenTofu version and provider requirements that platform/seaweedfs uses to manage SeaweedFS guests.

terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}
