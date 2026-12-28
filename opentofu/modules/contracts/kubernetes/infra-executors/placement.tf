# This file defines scheduling settings that K3s and Terrakube use to reserve workers for executor pods.

output "worker" {
  value = {
    key    = "infra.goodkind.io/workload"
    value  = "terrakube-executor"
    effect = "NoSchedule"
  }
}
