# This file wires trimmed Kubernetes and Cloudflare provider credentials that onepassword/connect uses to destroy retired Connect resources.

locals {
  k8s_cluster_ca_certificate   = trimspace(ephemeral.onepassword_item.k8s_cluster_ca.password)
  k8s_deployer_token           = trimspace(ephemeral.onepassword_item.k8s_deployer_token.password)
  cloudflare_service_api_token = trimspace(ephemeral.onepassword_item.cloudflare_service_api_token.password)
}
