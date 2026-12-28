# This file discovers k8s-tenant.json manifests and provisions isolated tenant namespaces, RBAC roles, and service account deployer token secrets.

locals {
  cluster_name                      = "infra"
  tenant_root_relative              = "../../.."
  tenant_glob                       = "*/**/k8s-tenant.json"
  tenant_path_format                = "%s/%s"
  deployer_name_format              = "%s-deployer"
  deployer_token_secret_format      = "%s-deployer-token"
  rbac_api_group                    = "rbac.authorization.k8s.io"
  rbac_role_kind                    = "Role"
  rbac_cluster_role_kind            = "ClusterRole"
  rbac_service_account_kind         = "ServiceAccount"
  rbac_group_kind                   = "Group"
  sso_cluster_admin_binding_name    = "sso-infra-admins-cluster-admin"
  sso_cluster_admin_role_name       = "cluster-admin"
  auth_delegator_sa_key             = "auth_delegator_service_account"
  auth_delegator_binding_format     = "%s-auth-delegator"
  auth_delegator_cluster_role       = "system:auth-delegator"
  service_account_annotation_key    = "kubernetes.io/service-account.name"
  service_account_token_secret_type = "kubernetes.io/service-account-token"
  wait_for_service_account_token    = true
  empty_string                      = ""
  lookup_default                    = null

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

resource "kubernetes_namespace_v1" "tenant" {
  for_each = local.tenants

  metadata {
    name = each.key
  }
}

resource "kubernetes_service_account_v1" "deployer" {
  for_each = local.tenants

  metadata {
    name      = each.value.deployer_name
    namespace = lookup(local.tenant_namespace_names, each.key, local.lookup_default)
  }
}

resource "kubernetes_role_v1" "deployer" {
  for_each = local.tenants

  metadata {
    name      = each.value.deployer_name
    namespace = lookup(local.tenant_namespace_names, each.key, local.lookup_default)
  }

  rule {
    api_groups = local.deployer_api_groups
    resources  = local.deployer_resources
    verbs      = local.deployer_verbs
  }
}

resource "kubernetes_role_binding_v1" "deployer" {
  for_each = local.tenants

  metadata {
    name      = each.value.deployer_name
    namespace = lookup(local.tenant_namespace_names, each.key, local.lookup_default)
  }

  role_ref {
    api_group = local.rbac_api_group
    kind      = local.rbac_role_kind
    name      = lookup(local.tenant_role_names, each.key, local.lookup_default)
  }

  subject {
    kind      = local.rbac_service_account_kind
    name      = lookup(local.tenant_service_account_names, each.key, local.lookup_default)
    namespace = lookup(local.tenant_namespace_names, each.key, local.lookup_default)
  }
}

resource "kubernetes_cluster_role_binding_v1" "auth_delegator" {
  for_each = local.auth_delegator_tenants

  metadata {
    name = each.value.binding_name
  }

  role_ref {
    api_group = local.rbac_api_group
    kind      = local.rbac_cluster_role_kind
    name      = local.auth_delegator_cluster_role
  }

  subject {
    kind      = local.rbac_service_account_kind
    name      = each.value.service_account
    namespace = lookup(local.tenant_namespace_names, each.key, local.lookup_default)
  }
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
}

resource "kubernetes_secret_v1" "deployer_token" {
  for_each = local.tenants

  metadata {
    name      = each.value.token_secret_name
    namespace = lookup(local.tenant_namespace_names, each.key, local.lookup_default)
    annotations = {
      (local.service_account_annotation_key) = lookup(local.tenant_service_account_names, each.key, local.lookup_default)
    }
  }

  type                           = local.service_account_token_secret_type
  wait_for_service_account_token = local.wait_for_service_account_token
}
