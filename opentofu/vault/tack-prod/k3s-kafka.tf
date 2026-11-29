locals {
  audit_worker_key = "tack_k3s_worker_1"
  audit_worker     = module.k3s_worker_vm[local.audit_worker_key].guest
  audit_namespace  = module.configuration.application_identity.namespace
  audit_placement = {
    nodeSelector = { "kubernetes.io/hostname" = module.k3s_agent[local.audit_worker_key].node_name }
    tolerations  = [{ key = "workload", operator = "Equal", value = "opt-in", effect = "NoSchedule" }]
  }
}

resource "pveguest_file" "kafka_manifest" {
  node = module.tack_k3s.node
  vmid = module.tack_k3s.vmid
  kind = "qemu"
  path = "/var/lib/rancher/k3s/server/manifests/tack-kafka.yaml"
  content = templatefile("${path.module}/files/kafka.yaml.tftpl", {
    namespace   = local.audit_namespace
    image       = module.configuration.kafka_image
    placement   = local.audit_placement
    properties  = file("${path.module}/files/kafka.properties")
    application = module.configuration.application_identity.name
  })
  depends_on = [module.tack_application, pveguest_systemd_unit.kafka_mount]
}
