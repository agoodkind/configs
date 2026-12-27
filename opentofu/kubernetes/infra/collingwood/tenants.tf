# This file discovers k8s-tenant.json manifests, provisions isolated tenant namespaces and RBAC roles, and saves scoped deployer tokens and cluster CA certificates into each tenant vault.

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
  auth_delegator_sa_key             = "auth_delegator_service_account"
  auth_delegator_binding_format     = "%s-auth-delegator"
  auth_delegator_cluster_role       = "system:auth-delegator"
  service_account_annotation_key    = "kubernetes.io/service-account.name"
  service_account_token_secret_type = "kubernetes.io/service-account-token"
  wait_for_service_account_token    = true
  secret_token_data_key             = "token"
  secret_ca_data_key                = "ca.crt"
  tenant_deployer_token_title       = "k8s-deployer-token"
  tenant_cluster_ca_title           = "k8s-cluster-ca"
  default_tenant_token_version      = 1
  tenant_token_version_overrides    = {}
  tenant_vault_key                  = "vault"
  empty_string                      = ""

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

data "onepassword_vault" "tenant" {
  for_each = local.tenant_vault_names
  name     = each.value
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

resource "onepassword_item" "tenant_deployer_token" {
  for_each = local.onepassword_tenants

  vault               = lookup(local.tenant_vault_ids, each.key, local.lookup_default)
  title               = local.tenant_deployer_token_title
  category            = "password"
  password_wo         = lookup(local.tenant_deployer_tokens, each.key, local.lookup_default)
  password_wo_version = each.value.token_version
}

resource "onepassword_item" "tenant_cluster_ca" {
  for_each = local.onepassword_tenants

  vault               = lookup(local.tenant_vault_ids, each.key, local.lookup_default)
  title               = local.tenant_cluster_ca_title
  category            = "password"
  password_wo         = lookup(local.tenant_cluster_cas, each.key, local.lookup_default)
  password_wo_version = each.value.token_version
}
