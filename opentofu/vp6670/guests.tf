module "contracts" {
  source = "../modules/contracts"
}

module "vp6670" {
  source = "../hosts/vp6670"
}

locals {
  api_endpoint = "https://${module.vp6670.host.management_fqdn}:8006"
  api_token    = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"
  containers   = { for name, guest in module.vp6670.guests : name => guest if guest.kind == "lxc" }
  vms          = { for name, guest in module.vp6670.guests : name => guest if guest.kind == "qemu" }
}
