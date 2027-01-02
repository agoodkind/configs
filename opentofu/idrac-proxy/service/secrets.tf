# This file reads OpenBao credentials and writes a write-only Kubernetes Secret for Dell iDRAC passwords in namespace idrac-proxy.

locals {
  k8s_cluster_ca_path               = "idrac_proxy/k8s-cluster-ca"
  k8s_deployer_token_path           = "idrac_proxy/k8s-deployer-token"
  cloudflare_service_api_token_path = "idrac_proxy/cloudflare-service-api-token"
  cloudflare_access_aud_path        = "idrac_proxy/cloudflare-access-aud"
  secret_name                       = "idrac-proxy-credentials"
  secret_revision                   = "1"
  secret_revision_number            = 1
}

ephemeral "vault_kv_secret_v2" "k8s_cluster_ca" {
  mount = local.secrets_kv_mount
  name  = local.k8s_cluster_ca_path
}

ephemeral "vault_kv_secret_v2" "k8s_deployer_token" {
  mount = local.secrets_kv_mount
  name  = local.k8s_deployer_token_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_service_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_service_api_token_path
}

# Audience tags are non-secret public identifiers rendered into ConfigMap config.json.
data "vault_kv_secret_v2" "cloudflare_access_aud" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_access_aud_path
}

ephemeral "vault_kv_secret_v2" "idrac_password" {
  for_each = local.idrac_targets

  mount = local.secrets_kv_mount
  name  = each.value.password_secret_path
}

resource "kubernetes_secret_v1" "idrac_proxy" {
  metadata {
    name      = local.secret_name
    namespace = local.namespace
  }

  data_wo          = local.idrac_password_data
  data_wo_revision = local.secret_revision_number
}
