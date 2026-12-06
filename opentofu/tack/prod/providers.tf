terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
  }
}

provider "onepassword" {}

provider "pveguest" {
  nodes = { (module.vp6670.host.name) = {
    endpoint  = "https://${module.vp6670.host.management_fqdn}:8006"
    api_token = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_api_token.password}"
    insecure  = true
  } }
}
