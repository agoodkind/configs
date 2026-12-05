module "host" { source = "../../hosts/vp6670" }

output "value" { value = {
  "hostname"          = "tack-prod-001.${module.host.identity.guest_domain}"
  "proxmox_node"      = module.host.node.name
  "kind"              = "lxc"
  "mail_username"     = "host-tack-home-goodkind-io"
  "mail_from"         = "tack@goodkind.io"
  "node"              = module.host.node.key
  "vmid"              = 117
  "ipv6"              = "3d06:bad:b01::117"
  "mac_address"       = "BC:24:11:A3:52:17"
  "docker_v6_subnet"  = "3d06:bad:b01:0:7ac::/96"
  "docker_v6_gateway" = "3d06:bad:b01:0:7ac::1"
} }
