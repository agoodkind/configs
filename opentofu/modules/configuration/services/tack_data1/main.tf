module "host" { source = "../../hosts/vp6670" }

output "value" { value = {
  "hostname"          = "tack-data1.${module.host.identity.guest_domain}"
  "proxmox_node"      = module.host.node.name
  "kind"              = "lxc"
  "mail_username"     = "host-tack-data1-home-goodkind-io"
  "node"              = module.host.node.key
  "vmid"              = 120
  "ipv6"              = "3d06:bad:b01::120"
  "mac_address"       = "BC:24:11:A3:52:20"
  "docker_v6_subnet"  = "3d06:bad:b01:0:7ad::/96"
  "docker_v6_gateway" = "3d06:bad:b01:0:7ad::1"
} }
