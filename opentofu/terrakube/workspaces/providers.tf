# This file configures Terrakube and 1Password providers that terrakube/workspaces uses to manage Terrakube workspaces.

terraform {
  required_version = ">= 1.11"
  required_providers {
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    terrakube   = { source = "azbuilder/terrakube", version = ">= 0.35.1" }
  }
}

provider "onepassword" {}

provider "terrakube" {
  endpoint = "https://${module.terrakube_contracts.prod.dashboard_hostname}"
  token    = trimspace(ephemeral.onepassword_item.terrakube_api_token.password)
}
