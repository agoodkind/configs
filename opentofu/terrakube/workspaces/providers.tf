# This file configures Terrakube and 1Password providers that terrakube/workspaces uses to manage Terrakube workspaces.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    terrakube   = { source = "azbuilder/terrakube", version = ">= 0.35.1" }
  }
}

provider "onepassword" {}

provider "onepassword" {
  alias         = "p8z68"
  connect_url   = local.connect_host_url
  connect_token = local.workspace_token_values.p8z68
}

provider "onepassword" {
  alias         = "vp6670"
  connect_url   = local.connect_host_url
  connect_token = local.workspace_token_values.vp6670
}

provider "onepassword" {
  alias         = "xr11"
  connect_url   = local.connect_host_url
  connect_token = local.workspace_token_values.xr11
}

provider "terrakube" {
  endpoint = "https://${module.terrakube_contracts.api_hostname}"
  token    = trimspace(ephemeral.onepassword_item.terrakube_api_token.password)
}
