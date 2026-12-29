# This file defines a Retain StorageClass, Namespace/seaweedfs, scoped seaweedfs-deployer RBAC, an OpenBao deployer token secret, and SSO cluster-admin RBAC for kubernetes/storage/suburban.

locals {
  storage_class_name                = "local-path-retain"
  storage_provisioner_id            = "rancher.io/local-path"
  seaweedfs_namespace               = "seaweedfs"
  seaweedfs_deployer_name           = "seaweedfs-deployer"
  seaweedfs_deployer_token_name     = "seaweedfs-deployer-token"
  sso_cluster_admin_binding_name    = "sso-storage-admins-cluster-admin"
  sso_cluster_admin_role_name       = "cluster-admin"
  rbac_api_group                    = "rbac.authorization.k8s.io"
  rbac_role_kind                    = "Role"
  rbac_cluster_role_kind            = "ClusterRole"
  rbac_service_account_kind         = "ServiceAccount"
  rbac_group_kind                   = "Group"
  service_account_annotation_key    = "kubernetes.io/service-account.name"
  service_account_token_secret_type = "kubernetes.io/service-account-token"
  wait_for_service_account_token    = true
  deployer_api_groups = [
    "",
    "apps",
    "batch",
    "policy",
    "networking.k8s.io",
    "rbac.authorization.k8s.io",
  ]
  deployer_resources = ["*"]
  deployer_verbs     = ["*"]
}

resource "kubernetes_storage_class_v1" "local_path_retain" {
  metadata {
    name = local.storage_class_name
  }

  storage_provisioner = local.storage_provisioner_id
  reclaim_policy      = "Retain"
  volume_binding_mode = "WaitForFirstConsumer"

  depends_on = [module.k3s]
}

resource "kubernetes_namespace_v1" "seaweedfs" {
  metadata {
    name = local.seaweedfs_namespace
  }

  depends_on = [module.k3s]
}

resource "kubernetes_service_account_v1" "seaweedfs_deployer" {
  metadata {
    name      = local.seaweedfs_deployer_name
    namespace = one(kubernetes_namespace_v1.seaweedfs.metadata).name
  }
}

resource "kubernetes_role_v1" "seaweedfs_deployer" {
  metadata {
    name      = local.seaweedfs_deployer_name
    namespace = one(kubernetes_namespace_v1.seaweedfs.metadata).name
  }

  rule {
    api_groups = local.deployer_api_groups
    resources  = local.deployer_resources
    verbs      = local.deployer_verbs
  }
}

resource "kubernetes_role_binding_v1" "seaweedfs_deployer" {
  metadata {
    name      = local.seaweedfs_deployer_name
    namespace = one(kubernetes_namespace_v1.seaweedfs.metadata).name
  }

  role_ref {
    api_group = local.rbac_api_group
    kind      = local.rbac_role_kind
    name      = one(kubernetes_role_v1.seaweedfs_deployer.metadata).name
  }

  subject {
    kind      = local.rbac_service_account_kind
    name      = one(kubernetes_service_account_v1.seaweedfs_deployer.metadata).name
    namespace = one(kubernetes_namespace_v1.seaweedfs.metadata).name
  }
}

resource "kubernetes_secret_v1" "seaweedfs_deployer_token" {
  metadata {
    name      = local.seaweedfs_deployer_token_name
    namespace = one(kubernetes_namespace_v1.seaweedfs.metadata).name
    annotations = {
      (local.service_account_annotation_key) = one(kubernetes_service_account_v1.seaweedfs_deployer.metadata).name
    }
  }

  type                           = local.service_account_token_secret_type
  wait_for_service_account_token = local.wait_for_service_account_token
}

resource "vault_kv_secret_v2" "seaweedfs_deployer_token" {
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
