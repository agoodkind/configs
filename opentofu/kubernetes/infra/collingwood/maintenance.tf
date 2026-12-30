# Kubernetes uses Terrakube maintenance settings to pause new executor Jobs while active runs finish.
resource "kubernetes_config_map_v1" "maintenance" {
  metadata {
    name      = "terrakube-maintenance"
    namespace = local.tenant_namespace_names.terrakube
  }

  lifecycle {
    ignore_changes = [data]
  }
}

resource "kubernetes_manifest" "maintenance" {
  manifest = yamldecode(file("${path.module}/files/maintenance.yaml"))
}

resource "kubernetes_manifest" "maintenance_binding" {
  manifest = yamldecode(file("${path.module}/files/maintenance-binding.yaml"))
  depends_on = [
    kubernetes_config_map_v1.maintenance,
    kubernetes_manifest.maintenance,
  ]
}
