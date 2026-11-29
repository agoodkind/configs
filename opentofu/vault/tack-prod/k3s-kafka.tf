locals {
  audit_worker_key = "tack_k3s_worker_1"
  audit_worker     = module.k3s_worker_vm[local.audit_worker_key].guest
  audit_namespace  = module.configuration.application_identity.namespace
  audit_placement = {
    nodeSelector = { "kubernetes.io/hostname" = module.k3s_agent[local.audit_worker_key].node_name }
    tolerations  = [{ key = "workload", operator = "Equal", value = "opt-in", effect = "NoSchedule" }]
  }
}
