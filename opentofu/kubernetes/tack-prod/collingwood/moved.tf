# This file maps root namespace, RBAC, storage class, and operator resource addresses to module.tack_cluster so kubernetes/tack-prod/collingwood preserves existing state during cutover.

moved {
  from = kubernetes_namespace_v1.tack
  to   = module.tack_cluster.kubernetes_namespace_v1.tack
}

moved {
  from = kubernetes_service_account_v1.tack_deployer
  to   = module.tack_cluster.kubernetes_service_account_v1.tack_deployer
}

moved {
  from = kubernetes_role_v1.tack_deployer
  to   = module.tack_cluster.kubernetes_role_v1.tack_deployer
}

moved {
  from = kubernetes_role_binding_v1.tack_deployer
  to   = module.tack_cluster.kubernetes_role_binding_v1.tack_deployer
}

moved {
  from = kubernetes_secret_v1.tack_deployer_token
  to   = module.tack_cluster.kubernetes_secret_v1.tack_deployer_token
}

moved {
  from = onepassword_item.tack_deployer_token
  to   = module.tack_cluster.onepassword_item.tack_deployer_token
}

moved {
  from = kubernetes_storage_class_v1.local_path_retain
  to   = module.tack_cluster.kubernetes_storage_class_v1.local_path_retain
}

moved {
  from = helm_release.strimzi_kafka_operator
  to   = module.tack_cluster.helm_release.strimzi_kafka_operator
}

moved {
  from = helm_release.foundationdb_operator
  to   = module.tack_cluster.helm_release.foundationdb_operator
}

moved {
  from = helm_release.tidb_operator
  to   = module.tack_cluster.helm_release.tidb_operator
}
