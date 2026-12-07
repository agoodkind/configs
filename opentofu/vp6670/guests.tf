module "contracts" {
  source = "../modules/contracts"
}

locals {
  inventory = module.contracts.hosts.vp6670
  host      = local.inventory.host
  api_token = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"
}
