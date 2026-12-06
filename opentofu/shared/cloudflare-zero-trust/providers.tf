# This file configures Cloudflare, pveguest, and 1Password providers that shared/cloudflare-zero-trust uses to manage tunnels and Zero Trust access.

provider "onepassword" {}

ephemeral "onepassword_item" "cloudflare_tunnel_routes_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "tunnel-routes-api-token"
}

ephemeral "onepassword_item" "cloudflare_tunnel_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "tunnel-api-token"
}

ephemeral "onepassword_item" "cloudflare_zero_trust_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "zero-trust-api-token"
}

ephemeral "onepassword_item" "proxmox_vp6670_api_token" {
  vault = module.contracts.onepassword_vaults["proxmox-vp6670"]
  title = "api-token"
}

provider "cloudflare" {
  alias     = "tunnel_routes"
  api_token = ephemeral.onepassword_item.cloudflare_tunnel_routes_api_token.password
}

provider "cloudflare" {
  alias     = "tunnels"
  api_token = ephemeral.onepassword_item.cloudflare_tunnel_api_token.password
}

provider "cloudflare" {
  alias     = "zero_trust"
  api_token = ephemeral.onepassword_item.cloudflare_zero_trust_api_token.password
}

provider "pveguest" {
  nodes = {
    for connector in values(local.tack_connectors) : connector.guest.node => {
      endpoint  = format("https://%s:8006", strcontains(connector.hypervisor.address, ":") ? "[${connector.hypervisor.address}]" : connector.hypervisor.address)
      node_name = connector.hypervisor.node_name
      api_token = "${module.contracts.proxmox_token_principal}=${ephemeral.onepassword_item.proxmox_vp6670_api_token.password}"
      insecure  = true
    }
  }
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare  = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
    pveguest    = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.3" }
  }
}
