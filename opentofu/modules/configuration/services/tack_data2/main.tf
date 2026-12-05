module "host" { source = "../../hosts/vp6670" }

output "value" { value = {
  "hostname"          = "tack-data2.${module.host.identity.guest_domain}"
  "proxmox_node"      = module.host.node.name
  "kind"              = "lxc"
  "mail_username"     = "host-tack-data2-home-goodkind-io"
  "node"              = module.host.node.key
  "vmid"              = 121
  "ipv6"              = "3d06:bad:b01::121"
  "mac_address"       = "BC:24:11:A3:52:21"
  "docker_v6_subnet"  = "3d06:bad:b01:0:7ae::/96"
  "docker_v6_gateway" = "3d06:bad:b01:0:7ae::1"
} }
