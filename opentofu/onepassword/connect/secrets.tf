# This file looks up 1Password vault onepassword_connect by name and reads ephemeral Kubernetes and Cloudflare credentials for onepassword/connect teardown.

locals {
  k8s_api_endpoint                   = "https://control-k8s.vmnet.collingwood.goodkind.io:6443"
  connect_vault_name                 = "onepassword_connect"
  k8s_cluster_ca_title               = "k8s-cluster-ca"
  k8s_deployer_token_title           = "k8s-deployer-token"
  cloudflare_service_api_token_title = "cloudflare-service-api-token"
}

data "onepassword_vault" "connect_service" {
  name = local.connect_vault_name
}

ephemeral "onepassword_item" "k8s_cluster_ca" {
  vault = data.onepassword_vault.connect_service.uuid
  title = local.k8s_cluster_ca_title
}

ephemeral "onepassword_item" "k8s_deployer_token" {
  vault = data.onepassword_vault.connect_service.uuid
  title = local.k8s_deployer_token_title
}

ephemeral "onepassword_item" "cloudflare_service_api_token" {
  vault = data.onepassword_vault.connect_service.uuid
  title = local.cloudflare_service_api_token_title
}
