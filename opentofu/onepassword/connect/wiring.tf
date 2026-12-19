# This file wires shared contracts, K3s, cloudflared, and rendered manifest values for onepassword/connect.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vp6670" {
  source = "../../hosts/vp6670"
}

module "onepassword_connect_contracts" {
  source      = "../../modules/contracts/onepassword-connect"
  root_domain = module.contracts.root_domain
}

module "vault_proxmox_vp6670" {
  source = "../../modules/contracts/vaults/proxmox_vp6670"
}

module "vault_connect_service" {
  source = "../../modules/contracts/vaults/connect_service"
}

module "k3s" {
  source = "../../modules/platform/k3s"

  servers                      = local.k3s_servers
  initial_server               = local.k3s_initial_server
  k3s_artifact                 = local.k3s_artifact
  cluster_network              = local.cluster_network
  snapshots_enabled            = local.k3s_snapshots_enabled
  server_token                 = local.k3s_server_token
  server_token_version         = local.k3s_server_token_version
  registry_credentials         = local.k3s_registry_credentials
  registry_credentials_version = local.k3s_registry_credentials_version
}

module "cloudflared" {
  source = "../../modules/platform/cloudflared"

  guest            = local.cloudflared_guest
  tunnel_id        = module.onepassword_connect_contracts.tunnel_name
  token            = local.cloudflared_token
  token_version    = local.cloudflared_token_version
  connector_count  = local.cloudflared_connector_count
  namespace        = local.namespace
  connector_prefix = local.cloudflared_connector_prefix
  manifest_prefix  = local.cloudflared_manifest_prefix
  revision_label   = local.cloudflared_revision_label
  image            = local.cloudflared_image

  depends_on = [pveguest_file.namespace]
}

locals {
  host          = module.vp6670.host
  connect_guest = module.vp6670.guests.onepassword-connect

  proxmox_nodes = {
    (local.host.name) = {
      endpoint  = local.host.api_endpoint
      api_token = format(local.proxmox_token_format, module.contracts.proxmox_token_principal, ephemeral.onepassword_item.proxmox_api_token.password)
      insecure  = local.proxmox_insecure
    }
  }

  k3s_servers = {
    (local.connect_guest.name) = {
      node     = local.connect_guest.node
      vmid     = local.connect_guest.vmid
      hostname = local.connect_guest.hostname
      address  = local.connect_guest.address
    }
  }

  k3s_artifact = {
    version = local.k3s_version
    url     = format(local.k3s_download_url_format, replace(local.k3s_version, local.k3s_url_plus_search, local.k3s_url_plus_replacement))
    sha256  = local.k3s_sha256
  }

  k3s_server_token = trimspace(ephemeral.onepassword_item.k3s_server_token.password)

  k3s_registry_credentials = {
    username = local.k3s_registry_username
    token    = ephemeral.onepassword_item.ghcr_pull_token.password
  }

  cloudflared_guest = {
    node        = local.connect_guest.node
    vmid        = local.connect_guest.vmid
    dns_servers = local.host.dns_servers
  }

  cloudflared_token = trimspace(ephemeral.onepassword_item.cloudflared_tunnel_token.password)

  namespace_manifest_path = format(local.manifest_path_format, local.manifest_path, local.namespace_manifest_file)
  secret_manifest_path    = format(local.manifest_path_format, local.manifest_path, local.secret_manifest_file)
  chart_manifest_path     = format(local.manifest_path_format, local.manifest_path, local.chart_manifest_file)

  connect_secret_values = {
    (local.connect_secret_file) = one(ephemeral.onepassword_item.connect_credentials.file).content
  }

  connect_chart_values = indent(local.connect_values_indent, trimspace(yamlencode({
    connect = {
      create          = local.connect_enabled
      applicationName = local.connect_app_name
      serviceType     = local.connect_service_type
      credentialsName = local.connect_secret_name
      credentialsKey  = local.connect_secret_file
      api             = { httpPort = local.connect_api_port }
      podAnnotations = {
        (local.connect_revision_key) = tostring(local.connect_secret_revision)
      }
    }
    operator = { create = local.connect_operator_enable }
  })))
}
