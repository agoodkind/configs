# This file configures 1Password, Proxmox guest, and Kubernetes providers that terrakube/service uses to manage Terrakube VM 126 and its K3s workloads.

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
  client_certificate     = ephemeral.onepassword_item.cluster_admin_client_certificate.file[0].content
  client_key             = ephemeral.onepassword_item.cluster_admin_client_key.file[0].content
}
