# Kubernetes clusters use a Cloudflare DNS challenge to issue certificates for approved hostnames.

terraform {
  required_version = ">= 1.11"
  required_providers {
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
  }
}

variable "namespace" {
  type = string
}

variable "email" {
  type = string
}

variable "dns_names" {
  type = list(string)
}

variable "dns_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "token_revision" {
  type = number
}

locals {
  dns_secret_name = "letsencrypt-cloudflare"
  dns_secret_key  = "api-token"
}

resource "kubernetes_secret_v1" "dns" {
  metadata {
    name      = local.dns_secret_name
    namespace = var.namespace
  }
  data_wo = {
    (local.dns_secret_key) = var.dns_token
  }
  data_wo_revision = var.token_revision
}

resource "kubernetes_manifest" "issuer" {
  manifest = {
    apiVersion = "cert-manager.io/v1"
    kind       = "ClusterIssuer"
    metadata = {
      name = "letsencrypt"
    }
    spec = {
      acme = {
        email               = var.email
        server              = "https://acme-v02.api.letsencrypt.org/directory"
        privateKeySecretRef = { name = "letsencrypt-account" }
        solvers = [{
          selector = { dnsNames = var.dns_names }
          dns01 = {
            cloudflare = {
              apiTokenSecretRef = {
                name = local.dns_secret_name
                key  = local.dns_secret_key
              }
            }
          }
        }]
      }
    }
  }

  wait {
    condition {
      type   = "Ready"
      status = "True"
    }
  }

  depends_on = [kubernetes_secret_v1.dns]
}
