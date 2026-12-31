# This file defines Namespace/monitoring, scoped monitoring-deployer RBAC, an OpenBao deployer token secret, and SSO cluster-admin RBAC for kubernetes/monitoring/collingwood.

locals {
  monitoring_namespace                = "monitoring"
  monitoring_deployer_name            = "monitoring-deployer"
  monitoring_deployer_crd_reader_name = "monitoring-deployer-crd-reader"
  monitoring_deployer_token_name      = "monitoring-deployer-token"
  sso_cluster_admin_binding_name      = "sso-monitoring-admins-cluster-admin"
  sso_cluster_admin_role_name         = "cluster-admin"
  rbac_api_group                      = "rbac.authorization.k8s.io"
  rbac_role_kind                      = "Role"
  rbac_cluster_role_kind              = "ClusterRole"
  rbac_service_account_kind           = "ServiceAccount"
  rbac_group_kind                     = "Group"
  service_account_annotation_key      = "kubernetes.io/service-account.name"
  service_account_token_secret_type   = "kubernetes.io/service-account-token"
  wait_for_service_account_token      = true
  deployer_api_groups = [
    "",
    "apps",
    "batch",
    "policy",
    "networking.k8s.io",
    "rbac.authorization.k8s.io",
    "clickhouse.com",
    "mongodbcommunity.mongodb.com",
    "monitoring.coreos.com",
  ]
  deployer_resources    = ["*"]
  deployer_verbs        = ["*"]
  crd_reader_api_groups = ["apiextensions.k8s.io"]
  crd_reader_resources  = ["customresourcedefinitions"]
  crd_reader_verbs      = ["get", "list", "watch"]
}

resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = local.monitoring_namespace
  }

  depends_on = [module.k3s]
}

resource "kubernetes_service_account_v1" "monitoring_deployer" {
  metadata {
    name      = local.monitoring_deployer_name
    namespace = one(kubernetes_namespace_v1.monitoring.metadata).name
  }
}

resource "kubernetes_role_v1" "monitoring_deployer" {
  metadata {
    name      = local.monitoring_deployer_name
    namespace = one(kubernetes_namespace_v1.monitoring.metadata).name
  }

  rule {
    api_groups = local.deployer_api_groups
    resources  = local.deployer_resources
    verbs      = local.deployer_verbs
  }

  rule {
    api_groups = ["cert-manager.io"]
    resources  = ["certificates"]
    verbs      = ["get", "list", "watch", "create", "update", "patch", "delete"]
  }
}

resource "kubernetes_role_binding_v1" "monitoring_deployer" {
  metadata {
    name      = local.monitoring_deployer_name
    namespace = one(kubernetes_namespace_v1.monitoring.metadata).name
  }

  role_ref {
    api_group = local.rbac_api_group
    kind      = local.rbac_role_kind
    name      = one(kubernetes_role_v1.monitoring_deployer.metadata).name
  }

  subject {
    kind      = local.rbac_service_account_kind
    name      = one(kubernetes_service_account_v1.monitoring_deployer.metadata).name
    namespace = one(kubernetes_namespace_v1.monitoring.metadata).name
  }
}

resource "kubernetes_cluster_role_v1" "monitoring_deployer_crd_reader" {
  metadata {
    name = local.monitoring_deployer_crd_reader_name
  }

  rule {
    api_groups = local.crd_reader_api_groups
    resources  = local.crd_reader_resources
    verbs      = local.crd_reader_verbs
  }

  depends_on = [module.k3s]
}

resource "kubernetes_cluster_role_binding_v1" "monitoring_deployer_crd_reader" {
  metadata {
    name = local.monitoring_deployer_crd_reader_name
  }

  role_ref {
    api_group = local.rbac_api_group
    kind      = local.rbac_cluster_role_kind
    name      = one(kubernetes_cluster_role_v1.monitoring_deployer_crd_reader.metadata).name
  }

  subject {
    kind      = local.rbac_service_account_kind
    name      = one(kubernetes_service_account_v1.monitoring_deployer.metadata).name
    namespace = one(kubernetes_namespace_v1.monitoring.metadata).name
  }
}

resource "kubernetes_secret_v1" "monitoring_deployer_token" {
  metadata {
    name      = local.monitoring_deployer_token_name
    namespace = one(kubernetes_namespace_v1.monitoring.metadata).name
    annotations = {
      (local.service_account_annotation_key) = one(kubernetes_service_account_v1.monitoring_deployer.metadata).name
    }
  }

  type                           = local.service_account_token_secret_type
  wait_for_service_account_token = local.wait_for_service_account_token
}

resource "vault_kv_secret_v2" "monitoring_deployer_token" {
  mount                = local.secrets_kv_mount
  name                 = local.deployer_token_secret_path
  data_json_wo         = local.deployer_token_payload
  data_json_wo_version = local.deployer_token_secret_version
}

resource "kubernetes_cluster_role_binding_v1" "sso_cluster_admin" {
  metadata {
    name = local.sso_cluster_admin_binding_name
  }

  role_ref {
    api_group = local.rbac_api_group
    kind      = local.rbac_cluster_role_kind
    name      = local.sso_cluster_admin_role_name
  }

  subject {
    kind      = local.rbac_group_kind
    name      = module.sso_contracts.admin_group
    api_group = local.rbac_api_group
  }

  depends_on = [module.k3s]
}
