module "contracts" {
  source = "../modules/contracts"
}

locals {
  vp6670          = yamldecode(file("${path.root}/../hosts/vp6670.yaml"))
  management_fqdn = "pve.${local.vp6670.host.name}.management.${local.vp6670.host.site}.goodkind.io"
  api_endpoint    = "https://${local.management_fqdn}:8006"
  api_token       = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"

  guests = {
    for name, guest in local.vp6670.guests : name => merge(guest, {
      fqdn    = "${name}.vmnet.${local.vp6670.host.site}.goodkind.io"
      address = "${local.vp6670.host.guest_prefix}${guest.vmid}"
      mac     = "bc:24:11:00:${substr(format("%04d", guest.vmid), 0, 2)}:${substr(format("%04d", guest.vmid), 2, 2)}"
      ifname  = "vfct${guest.vmid}"
    })
  }
  containers = { for name, guest in local.guests : name => guest if guest.kind == "lxc" }
  vms        = { for name, guest in local.guests : name => guest if guest.kind == "qemu" }
}
