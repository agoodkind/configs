# This file defines Proxmox overlay configuration that poweredge/host uses to install host patches and roles.

locals {
  overlay_hosts = { poweredge = {
    ssh_host                   = local.host.ipv6
    node_name                  = "poweredge"
    commit                     = "9bd8a68b603a42cf2ef6901a8bc4c1b513c0bc19"
    guest_api                  = true
    kernel_modules             = null
    container_options          = null
    grub_cmdline_linux_default = "systemd.show_status=1"
  } }
}

module "overlay" {
  source   = "../../modules/overlay"
  for_each = local.overlay_hosts

  ssh_host              = each.value.ssh_host
  ssh_private_key       = data.onepassword_item.deployment_ssh_key.private_key_openssh
  node_name             = each.value.node_name
  commit                = each.value.commit
  guest_api             = each.value.guest_api
  automation_user       = local.shared_vars.proxmox_api_user
  kernel_modules        = each.value.kernel_modules
  acme_account          = local.acme_account
  acme_plugin           = local.acme_plugin
  retain_node_acme_role = true

  container_options = each.value.container_options

  grub_cmdline_linux_default = each.value.grub_cmdline_linux_default
}
