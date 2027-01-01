# This file defines Kubernetes Secret and Helm release resources that secrets/service deploys inside namespace secrets.

locals {
  k8s_api_endpoint        = "https://control-k8s.vmnet.collingwood.goodkind.io:6443"
  namespace               = "secrets"
  secrets_release_name    = "secrets"
  secrets_fullname        = "secrets"
  openbao_chart_repo      = "https://openbao.github.io/openbao-helm"
  openbao_chart_name      = "openbao"
  openbao_chart_version   = "0.30.9"
  secrets_skip_crds       = true
  unseal_secret_name      = "secrets-unseal-key"
  unseal_secret_key       = "current-key"
  unseal_secret_revision  = 1
  unseal_key_id           = "2026-12-26-v1"
  unseal_env_name         = "OPENBAO_STATIC_CURRENT_KEY"
  unseal_revision_key     = "secrets.goodkind.io/unseal-version"
  storage_size            = "5Gi"
  audit_storage_size      = "2Gi"
  audit_rotation_name     = "secrets-audit-rotation"
  audit_rotation_script   = "rotate-audit.sh"
  audit_rotation_format   = "%s/files/%s"
  local_storage_class     = "local-path"
  raft_replicas           = 3
  raft_join_address       = "http://secrets-active.secrets.svc.cluster.local:8200"
  secrets_values_template = "files/values.yaml.tftpl"
  template_path_format    = "%s/%s"
  snapshot_schedule       = "0 */6 * * *"
  snapshot_s3_host        = "ee7d7ca7d611ef8c2a07885e8362de0c.r2.cloudflarestorage.com"
  snapshot_s3_bucket      = "tofu-state"
  snapshot_s3_uri         = "s3://tofu-state/openbao-snapshots/"
  snapshot_s3_expire_days = "14"
  snapshot_bao_auth_path  = "kubernetes"
  snapshot_bao_role       = "snapshot"
  snapshot_s3_secret_path = "secret/secrets_service/s3_snapshot_credentials"
}

resource "kubernetes_secret_v1" "unseal_key" {
  metadata {
    name      = local.unseal_secret_name
    namespace = local.namespace
  }

  data_wo          = local.unseal_secret_values
  data_wo_revision = local.unseal_secret_revision
}

resource "kubernetes_config_map_v1" "audit_rotation" {
  metadata {
    name      = local.audit_rotation_name
    namespace = local.namespace
  }

  data = local.audit_rotation_data
}

resource "helm_release" "secrets" {
  name       = local.secrets_release_name
  namespace  = local.namespace
  repository = local.openbao_chart_repo
  chart      = local.openbao_chart_name
  version    = local.openbao_chart_version
  skip_crds  = local.secrets_skip_crds
  values     = local.secrets_helm_values

  depends_on = [kubernetes_secret_v1.unseal_key, kubernetes_config_map_v1.audit_rotation]
}
