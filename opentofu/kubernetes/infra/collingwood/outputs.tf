# This file exports critical cluster and control-plane tenant scopes that Terrakube OPA policies inspect on kubernetes/infra/collingwood.

output "maintenance_critical_resources" {
  description = "Critical K3s cluster, CoreDNS, admin RBAC, and secrets or terrakube tenant resources on Collingwood infra cluster."
  value = {
    maintenance_class = "service_restart"
    instance_prefixes = [
      "kubernetes_namespace_v1.tenant[\"secrets\"]",
      "kubernetes_namespace_v1.tenant[\"terrakube\"]",
      "kubernetes_service_account_v1.deployer[\"secrets\"]",
      "kubernetes_service_account_v1.deployer[\"terrakube\"]",
      "kubernetes_role_v1.deployer[\"secrets\"]",
      "kubernetes_role_v1.deployer[\"terrakube\"]",
      "kubernetes_role_binding_v1.deployer[\"secrets\"]",
      "kubernetes_role_binding_v1.deployer[\"terrakube\"]",
      "kubernetes_cluster_role_binding_v1.auth_delegator[\"secrets\"]",
      "kubernetes_cluster_role_binding_v1.auth_delegator[\"terrakube\"]",
      "kubernetes_secret_v1.deployer_token[\"secrets\"]",
      "kubernetes_secret_v1.deployer_token[\"terrakube\"]",
    ]
  }

  depends_on = [
    module.k3s,
    pveguest_file.storage_unit,
    kubernetes_node_taint.control_plane,
    kubernetes_config_map_v1.coredns_custom,
    kubernetes_cluster_role_binding_v1.sso_cluster_admin,
  ]
}
