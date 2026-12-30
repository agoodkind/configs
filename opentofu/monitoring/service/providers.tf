# This file configures OpenBao, Kubernetes, Helm, Cloudflare, SMTP2GO, and random providers that monitoring/service uses to deploy observability workloads without hypervisor credentials.

locals {
  approle_login_path = "auth/approle/login"
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    helm       = { source = "hashicorp/helm", version = ">= 3.3.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    random     = { source = "hashicorp/random", version = ">= 3.9.1" }
    smtp2go    = { source = "registry.tf.infra.goodkind.io/goodkind/smtp2go", version = ">= 0.1.0" }
    vault      = { source = "hashicorp/vault", version = ">= 5.14.0" }
  }
}

provider "vault" {
  skip_child_token = true

  auth_login {
    path = local.approle_login_path

    parameters = {
      role_id   = local.vault_role_id
      secret_id = local.vault_secret_id
    }
  }
}

provider "kubernetes" {
  host                   = module.cluster_contract.api_endpoint
  cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
  token                  = local.k8s_deployer_token
}

provider "helm" {
  kubernetes = {
    host                   = module.cluster_contract.api_endpoint
    cluster_ca_certificate = module.cluster_contract.cluster_ca_certificate
    token                  = local.k8s_deployer_token
  }
}

provider "cloudflare" {
  api_token = local.cloudflare_service_api_token
}

provider "smtp2go" {
  api_key = local.smtp2go_api_key
}
