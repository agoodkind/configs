# Export VP6670 identity and inventory for host and service modules.

locals {
  settings = yamldecode(file("${path.module}/settings.yaml"))
  node     = { key = "vp6670", name = module.identity.value.hostname }
  guest    = merge(local.settings.guest, { node_name = local.node.name })
}

output "node" { value = local.node }
output "guest" { value = local.guest }

output "k3s_host" {
  value = {
    installation    = local.settings.installation
    endpoint        = module.identity.value.api_endpoint
    guest_domain    = module.identity.value.guest_domain
    node_name       = local.node.name
    lock_endpoint   = local.lock_endpoint
    guest           = local.guest
    guest_networks  = local.settings.guest_networks
    sriov           = local.settings.sriov
    insecure        = local.settings.insecure
    token_principal = local.settings.token_principal
  }
}
