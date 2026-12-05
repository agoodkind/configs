module "host" { source = "../../hosts/vp6670" }

output "value" { value = {
  "hostname"     = "seaweedfs.${module.host.identity.guest_domain}"
  "proxmox_node" = module.host.node.name
  "kind"         = "lxc"
  "node"         = module.host.node.key
  "vmid"         = 118
  "ipv6"         = "3d06:bad:b01::118"
} }
