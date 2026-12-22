# This file defines OpenSearch Helm releases, credentials, roles, users, and role bindings for Tack workspaces.

locals {
  opensearch_api_version = "opensearch.org/v1"

  opensearch_kinds = {
    role              = "OpensearchRole"
    user              = "OpensearchUser"
    user_role_binding = "OpensearchUserRoleBinding"
  }

  opensearch_node_stats_permission = "cluster:monitor/nodes/stats"

  opensearch_runtime_base_cluster_permissions = [
    "cluster:monitor/main",
    "cluster:monitor/health",
    "cluster:monitor/state",
    "indices:data/write/bulk",
    "indices:data/read/mget",
    "indices:admin/aliases",
    "cluster:admin/opensearch/ml/models/search",
    "cluster:admin/opensearch/ml/deploy_model",
    "cluster:admin/opensearch/ml/deploy_model_on_nodes",
    "cluster:admin/opensearch/ml/models/get",
    "cluster:admin/opensearch/ml/tasks/get",
    "cluster:admin/opensearch/ml/tasks/search",
    "cluster:admin/opensearch/ml/profile/nodes",
    "cluster:admin/opensearch/ml/predict",
    "cluster:admin/opensearch/ml/stats/nodes",
  ]

  opensearch_runtime_index_permissions = tolist([
    {
      indexPatterns = tolist([
        "node-pages",
        "node-pages-*",
      ])
      allowedActions = tolist([
        "indices:admin/create",
        "indices:admin/get",
        "indices:admin/delete",
        "indices:admin/mappings/get",
        "indices:monitor/settings/get",
        "indices:admin/settings/update",
        "indices:admin/resize",
        "indices:admin/refresh*",
        "indices:admin/aliases",
        "indices:admin/aliases/get",
        "indices:monitor/stats",
        "indices:data/write/bulk*",
        "indices:data/write/index",
        "indices:data/write/update",
        "indices:data/read/mget*",
        "indices:data/read/search*",
        "indices:data/read/point_in_time/create",
        "indices:data/read/point_in_time/delete",
      ])
    },
    {
      indexPatterns = tolist([
        "*",
      ])
      allowedActions = tolist([
        "indices:admin/aliases/get",
      ])
    },
  ])

  opensearch_maintenance_cluster_permissions = tolist([
    "cluster:admin/opensearch/ml/register_model",
    "cluster:admin/opensearch/ml/connectors/search",
  ])
}

resource "kubernetes_secret_v1" "opensearch_runtime" {
  for_each = local.opensearch_runtime_secrets

  metadata {
    name      = each.value.name
    namespace = var.namespace
  }

  data_wo = {
    (local.opensearch_secret_key) = var.opensearch_runtime_password
  }
  data_wo_revision = each.value.revision

  lifecycle {
    ignore_changes = [metadata]
  }
}

resource "kubernetes_secret_v1" "opensearch_maintenance" {
  for_each = local.opensearch_maintenance_secrets

  metadata {
    name      = each.value.name
    namespace = var.namespace
  }

  data_wo = {
    (local.opensearch_secret_key) = var.opensearch_maintenance_password
  }
  data_wo_revision = each.value.revision

  lifecycle {
    ignore_changes = [metadata]
  }
}

resource "helm_release" "opensearch" {
  for_each = local.opensearch_releases

  name       = each.value.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = each.value.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      clusterName = each.value.release_name
      version     = each.value.version
      image       = each.value.image
      replicas    = each.value.replicas
      storage = {
        class = var.storage_class
        size  = each.value.storage_size
      }
      jvm = each.value.jvm
      resources = {
        requests = {
          cpu    = each.value.cpu_request
          memory = each.value.memory_request
        }
        limits = {
          cpu    = each.value.cpu_limit
          memory = each.value.memory_limit
        }
      }
    })
  ]
}

resource "kubernetes_manifest" "opensearch_runtime_role" {
  for_each = local.opensearch_runtime_roles

  manifest = {
    apiVersion = local.opensearch_api_version
    kind       = local.opensearch_kinds.role
    metadata = {
      name      = each.value.name
      namespace = var.namespace
    }
    spec = {
      opensearchCluster = {
        name = each.value.cluster_name
      }
      clusterPermissions = each.value.cluster_permissions
      indexPermissions   = local.opensearch_runtime_index_permissions
    }
  }

  depends_on = [helm_release.opensearch]
}

resource "kubernetes_manifest" "opensearch_maintenance_role" {
  for_each = local.opensearch_releases

  manifest = {
    apiVersion = local.opensearch_api_version
    kind       = local.opensearch_kinds.role
    metadata = {
      name      = each.value.maintenance_role
      namespace = var.namespace
    }
    spec = {
      opensearchCluster = {
        name = each.value.release_name
      }
      clusterPermissions = local.opensearch_maintenance_cluster_permissions
    }
  }

  depends_on = [helm_release.opensearch]
}

resource "kubernetes_manifest" "opensearch_runtime_user" {
  for_each = local.opensearch_releases

  manifest = {
    apiVersion = local.opensearch_api_version
    kind       = local.opensearch_kinds.user
    metadata = {
      name      = each.value.runtime_user
      namespace = var.namespace
    }
    spec = {
      opensearchCluster = {
        name = each.value.release_name
      }
      passwordFrom = {
        name = each.value.runtime_secret_name
        key  = local.opensearch_secret_key
      }
    }
  }

  depends_on = [
    helm_release.opensearch,
    kubernetes_secret_v1.opensearch_runtime,
  ]
}

resource "kubernetes_manifest" "opensearch_maintenance_user" {
  for_each = local.opensearch_maintenance_releases

  manifest = {
    apiVersion = local.opensearch_api_version
    kind       = local.opensearch_kinds.user
    metadata = {
      name      = each.value.maintenance_user
      namespace = var.namespace
    }
    spec = {
      opensearchCluster = {
        name = each.value.release_name
      }
      passwordFrom = {
        name = each.value.maintenance_secret_name
        key  = local.opensearch_secret_key
      }
    }
  }

  depends_on = [
    helm_release.opensearch,
    kubernetes_secret_v1.opensearch_maintenance,
  ]
}

resource "kubernetes_manifest" "opensearch_runtime_role_binding" {
  for_each = local.opensearch_runtime_roles

  manifest = {
    apiVersion = local.opensearch_api_version
    kind       = local.opensearch_kinds.user_role_binding
    metadata = {
      name      = each.value.name
      namespace = var.namespace
    }
    spec = {
      opensearchCluster = {
        name = each.value.cluster_name
      }
      roles = tolist([each.value.name])
      users = each.value.users
    }
  }

  depends_on = [
    kubernetes_manifest.opensearch_runtime_role,
    kubernetes_manifest.opensearch_runtime_user,
    kubernetes_manifest.opensearch_maintenance_user,
  ]
}

resource "kubernetes_manifest" "opensearch_maintenance_role_binding" {
  for_each = local.opensearch_maintenance_releases

  manifest = {
    apiVersion = local.opensearch_api_version
    kind       = local.opensearch_kinds.user_role_binding
    metadata = {
      name      = each.value.maintenance_role
      namespace = var.namespace
    }
    spec = {
      opensearchCluster = {
        name = each.value.release_name
      }
      roles = tolist([each.value.maintenance_role])
      users = tolist([each.value.maintenance_user])
    }
  }

  depends_on = [
    kubernetes_manifest.opensearch_maintenance_role,
    kubernetes_manifest.opensearch_maintenance_user,
  ]
}
