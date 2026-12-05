module "host" { source = "../../hosts/vp6670" }

output "value" { value = {
  "hostname"          = "tack-data3.${module.host.identity.guest_domain}"
  "proxmox_node"      = module.host.node.name
  "kind"              = "lxc"
  "mail_username"     = "host-tack-data3-home-goodkind-io"
  "node"              = module.host.node.key
  "vmid"              = 122
  "ipv6"              = "3d06:bad:b01::122"
  "mac_address"       = "BC:24:11:A3:52:22"
  "docker_v6_subnet"  = "3d06:bad:b01:0:7af::/96"
  "docker_v6_gateway" = "3d06:bad:b01:0:7af::1"
} }
