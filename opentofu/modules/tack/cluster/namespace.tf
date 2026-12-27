# This file defines Namespace/tack, scoped tack-deployer RBAC credentials, and an OpenBao token secret that Tack clusters provide for application deployment authentication.

locals {
  secret_path_format            = "%s/%s"
  deployer_token_secret_version = 1
}

resource "kubernetes_namespace_v1" "tack" {
  metadata {
    name = "tack"
  }
}

resource "kubernetes_service_account_v1" "tack_deployer" {
  metadata {
    name      = "tack-deployer"
    namespace = kubernetes_namespace_v1.tack.metadata[0].name
  }
}

resource "kubernetes_role_v1" "tack_deployer" {
  metadata {
    name      = "tack-deployer"
    namespace = kubernetes_namespace_v1.tack.metadata[0].name
  }

  rule {
    api_groups = [
      "",
      "apps",
      "batch",
      "policy",
      "networking.k8s.io",
      "rbac.authorization.k8s.io",
      "pingcap.com",
      "kafka.strimzi.io",
      "apps.foundationdb.org",
      "opensearch.org",
    ]
    resources = ["*"]
    verbs     = ["*"]
  }
}

resource "kubernetes_role_binding_v1" "tack_deployer" {
  metadata {
    name      = "tack-deployer"
    namespace = kubernetes_namespace_v1.tack.metadata[0].name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role_v1.tack_deployer.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.tack_deployer.metadata[0].name
    namespace = kubernetes_namespace_v1.tack.metadata[0].name
  }
}

resource "kubernetes_secret_v1" "tack_deployer_token" {
  metadata {
    name      = "tack-deployer-token"
    namespace = kubernetes_namespace_v1.tack.metadata[0].name
    annotations = {
      "kubernetes.io/service-account.name" = kubernetes_service_account_v1.tack_deployer.metadata[0].name
    }
  }

  type                           = "kubernetes.io/service-account-token"
  wait_for_service_account_token = true
}

resource "vault_kv_secret_v2" "tack_deployer_token" {
  mount                = var.secrets_kv_mount
  name                 = local.deployer_token_secret_path
  data_json_wo         = local.deployer_token_payload
  data_json_wo_version = local.deployer_token_secret_version
}

resource "kubernetes_cluster_role_v1" "tack_deployer_crd_reader" {
  metadata {
    name = "tack-deployer-crd-reader"
  }

  rule {
    api_groups = ["apiextensions.k8s.io"]
    resources  = ["customresourcedefinitions"]
    verbs      = ["get", "list"]
  }
}

resource "kubernetes_cluster_role_binding_v1" "tack_deployer_crd_reader" {
  metadata {
    name = "tack-deployer-crd-reader"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = one(kubernetes_cluster_role_v1.tack_deployer_crd_reader.metadata).name
  }

  subject {
    kind      = "ServiceAccount"
    name      = one(kubernetes_service_account_v1.tack_deployer.metadata).name
    namespace = one(kubernetes_namespace_v1.tack.metadata).name
  }
}
