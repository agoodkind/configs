# This file defines providers that terrakube/service uses to manage VM 126 and K3s.

terraform {
  required_version = ">= 1.11"
  required_providers {
    kubernetes  = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "onepassword" {}

provider "pveguest" {
  nodes = { (local.host.name) = {
    endpoint  = local.host.api_endpoint
    api_token = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"
    insecure  = true
  } }
}

provider "kubernetes" {
  host                   = "https://[${local.terrakube.address}]:6443"
  cluster_ca_certificate = module.terrakube_contracts.k3s_cluster_ca_certificate
  client_certificate     = one(ephemeral.onepassword_item.cluster_admin_client_certificate.file).content
  client_key             = one(ephemeral.onepassword_item.cluster_admin_client_key.file).content
}
