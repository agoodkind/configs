# This file defines uplink bridge DHCPv4, SLAAC, internal NAT masquerading, and management bridge resources on Suburban hypervisor.

locals {
  uplink_bridge                = "vmbr0"
  uplink_port                  = "nic1"
  uplink_comment               = "Xfinity WAN uplink"
  suburban_internal_ipv4_cidr  = "10.240.0.0/16"
  suburban_internal_ipv6_cidr  = "3d06:bad:b01:200::/56"
  uplink_sysctl_path           = "/etc/sysctl.d/99-p8z68-uplink-ipv6.conf"
  uplink_dhcp_policy_path      = "/etc/network/ifupdown2/policy.d/dhcp.json"
  uplink_interface_config_path = "/etc/network/interfaces.d/p8z68-uplink"

  uplink_files = {
    dhcp_policy = {
      path    = local.uplink_dhcp_policy_path
      content = file("${path.module}/network/dhcp-policy.json")
    }
    interface = {
      path = local.uplink_interface_config_path
      content = templatefile("${path.module}/network/p8z68-uplink.tftpl", {
        uplink_bridge      = local.uplink_bridge
        suburban_ipv4_cidr = local.suburban_internal_ipv4_cidr
        suburban_ipv6_cidr = local.suburban_internal_ipv6_cidr
        sysctl_path        = local.uplink_sysctl_path
      })
    }
    sysctl = {
      path    = local.uplink_sysctl_path
      content = file("${path.module}/network/uplink-ipv6.conf")
    }
  }
}

resource "remote_file" "uplink_ipv6" {
  for_each = local.uplink_files

  conn {
    host        = "[${module.inventory.host.management_ipv6}]"
    user        = "root"
    private_key = data.onepassword_item.deployment_ssh_key.private_key_openssh
  }

  path        = each.value.path
  content     = each.value.content
  permissions = "0644"
}

resource "proxmox_network_linux_bridge" "uplink" {
  provider  = proxmox.suburban
  node_name = module.inventory.host.proxmox_node
  name      = local.uplink_bridge
  ports     = [local.uplink_port]
  autostart = true
  comment   = local.uplink_comment

  depends_on = [remote_file.uplink_ipv6]
}

resource "proxmox_network_linux_bridge" "management" {
  provider  = proxmox.suburban
  node_name = module.inventory.host.proxmox_node
  name      = module.inventory.host.management_interface
  autostart = true
  address   = module.inventory.host.management_ipv4_cidr
  address6  = module.inventory.host.management_ipv6_cidr
}

resource "terraform_data" "uplink_ipv6_activate" {
  triggers_replace = [
    filesha256("${path.module}/network/activate-uplink-ipv6.sh"),
    local.uplink_ipv6_content_hashes,
  ]

  lifecycle {
    create_before_destroy = true
  }

  connection {
    type        = "ssh"
    host        = module.inventory.host.management_ipv6
    user        = "root"
    private_key = data.onepassword_item.deployment_ssh_key.private_key_openssh
  }

  provisioner "remote-exec" {
    script = "${path.module}/network/activate-uplink-ipv6.sh"
  }

  depends_on = [
    proxmox_network_linux_bridge.uplink,
    proxmox_network_linux_bridge.management,
  ]
}
