# Export Vault settings for host and service modules.

locals {
  settings = yamldecode(file("${path.module}/settings.yaml"))
  node     = { key = "vault", name = local.settings.node_name }
}

output "node" { value = local.node }
output "guest" { value = local.settings.guest }
