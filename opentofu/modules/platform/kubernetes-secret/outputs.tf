output "name" {
  description = "Managed Kubernetes Secret name."
  value       = kubernetes_secret_v1.this.metadata[0].name
}

output "namespace" {
  description = "Namespace containing the managed Kubernetes Secret."
  value       = kubernetes_secret_v1.this.metadata[0].namespace
}
