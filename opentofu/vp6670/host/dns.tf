resource "proxmox_virtual_environment_dns" "host" {
  node_name = local.host.node.name
  domain    = "home.goodkind.io"
  servers   = ["45.90.28.0", "2a07:a8c0::7d:698e"]
}
