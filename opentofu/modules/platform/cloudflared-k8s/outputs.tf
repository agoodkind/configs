# This file exports critical Cloudflare Tunnel workload resources that protected workspaces inspect for maintenance gating.

output "maintenance_critical_resources" {
  description = "Runtime-critical Cloudflare Tunnel deployment and token secret owned by modules/platform/cloudflared-k8s."
  value       = true

  depends_on = [
    kubernetes_deployment_v1.cloudflared,
    kubernetes_secret_v1.token,
  ]
}
