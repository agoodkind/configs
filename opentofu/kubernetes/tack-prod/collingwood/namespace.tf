# This file manages Namespace/tack, scoped tack-deployer RBAC credentials, and a 1Password token item that tack/prod uses to authenticate to Collingwood production K3s.

resource "kubernetes_namespace_v1" "tack" {
  metadata {
    name = "tack"
  }

  lifecycle {
    ignore_changes = [
      metadata[0].annotations,
      metadata[0].labels,
    ]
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

resource "onepassword_item" "tack_deployer_token" {
  vault    = module.contracts.onepassword_vaults.kubernetes_tack_prod
  title    = "k8s-deployer-token-collingwood"
  category = "password"
  password = kubernetes_secret_v1.tack_deployer_token.data["token"]
}
