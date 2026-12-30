# This file wires shared contracts, discovered cloudflare-sso.yaml manifests, vault references, and derived tunnel settings that shared/cloudflare-zero-trust uses for tunnels and Zero Trust policies.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "sso_contracts" {
  source = "../../modules/contracts/sso"
}

module "vp6670" {
  source = "../../hosts/collingwood/vp6670/guests"
}

module "vp6670_infra" {
  source = "../../hosts/collingwood/vp6670/infra-guests"
}

module "tack_contracts" {
  source = "../../modules/contracts/tack"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "collingwood_addressing" {
  source = "../../modules/addressing/collingwood"
}

module "suburban_addressing" {
  source = "../../modules/addressing/suburban"
}

module "cloudflare" {
  source = "../../modules/cloudflare"

  providers = {
    cloudflare         = cloudflare.zero_trust
    cloudflare.tunnels = cloudflare.tunnels
  }

  account_id  = module.contracts.cloudflare_account_id
  owner_email = module.contracts.cloudflare_owner_email

  berylax_beacon_sockaddr = local.berylax_beacon_sockaddr
  berylax_beacon_sha256   = local.berylax_beacon_sha256
  lan_ipv6_cidr           = module.collingwood_addressing.networks.management.cidr

  warp_include = local.warp_include
}

locals {
  secrets_hostname                     = module.secrets_contracts.hostname
  secrets_api_domain                   = format(local.secrets_api_domain_format, local.secrets_hostname, local.secrets_api_path)
  secrets_kv_mount                     = module.secrets_contracts.kv_mount
  vault_role_id                        = trimspace(var.vault_role_id)
  vault_secret_id                      = trimspace(var.vault_secret_id)
  cloudflare_tunnel_routes_api_token   = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_tunnel_routes_api_token.data.value))
  cloudflare_tunnel_api_token          = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_tunnel_api_token.data.value))
  cloudflare_zero_trust_api_token      = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_zero_trust_api_token.data.value))
  cloudflare_account_token_minter      = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_account_token_minter.data.value))
  proxmox_vp6670_api_token             = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_vp6670_api_token.data.value))
  google_workspace_oauth_client_id     = trimspace(tostring(data.vault_kv_secret_v2.google_workspace_oauth.data.client_id))
  google_workspace_oauth_client_secret = trimspace(tostring(data.vault_kv_secret_v2.google_workspace_oauth.data.client_secret))
  tack_static_routes                   = sort(concat(module.vp6670.guest_routes, module.vp6670_infra.guest_routes))

  tack_alias_ingress = [
    for hostname in keys(module.tack_contracts.domain_aliases) : {
      hostname       = hostname
      service        = local.tack_origin
      origin_request = { http_host_header = local.tack_home_hostname }
    }
  ]

  pveguest_nodes = {
    for connector in values(local.tack_connectors) : connector.guest.node => {
      endpoint  = connector.hypervisor.api_endpoint
      node_name = connector.hypervisor.node_name
      api_token = local.proxmox_vp6670_api_token
      insecure  = local.proxmox_tls_insecure
    }
  }

  sso_manifest_root  = format(local.sso_path_join_format, path.module, local.sso_manifest_root_relative)
  sso_manifest_files = fileset(local.sso_manifest_root, local.sso_manifest_glob)
  sso_template_vars = {
    collingwood_management    = module.collingwood_addressing.networks.management.base
    collingwood_management_v4 = module.collingwood_addressing.networks.management.ipv4_base
    suburban_management       = module.suburban_addressing.networks.management.base
    suburban_management_v4    = module.suburban_addressing.networks.management.ipv4_base
  }

  sso_manifests = {
    for rel_path in local.sso_manifest_files :
    rel_path => yamldecode(templatefile(format(local.sso_path_join_format, local.sso_manifest_root, rel_path), local.sso_template_vars))
  }

  berylax_beacon_sockaddr    = format(local.berylax_beacon_sockaddr_format, module.collingwood_addressing.networks.beacon.ipv4_address, local.berylax_beacon_port)
  suburban_ipv4_block        = module.suburban_addressing.ipv4_block
  suburban_ipv6_block        = module.suburban_addressing.site_block
  suburban_p8z68_ipv4_route  = format(local.ipv4_host_route_format, cidrhost(module.suburban_addressing.networks.management.ipv4_cidr, local.suburban_p8z68_ipv4_host))
  suburban_p8z68_ipv6_route  = format(local.ipv6_host_route_format, module.suburban_addressing.networks.management.base, local.suburban_p8z68_ipv6_host)
  pikvm_route                = format(local.ipv4_host_route_format, cidrhost(module.suburban_addressing.networks.management.ipv4_cidr, local.pikvm_ipv4_host))
  pikvm_ipv6_route           = format(local.ipv6_host_route_format, module.suburban_addressing.networks.management.base, local.pikvm_ipv6_host)
  suburban_imac_ipv4_route   = format(local.ipv4_host_route_format, cidrhost(module.suburban_addressing.networks.management.ipv4_cidr, local.suburban_imac_ipv4_host))
  suburban_imac_ipv6_route   = format(local.ipv6_host_route_format, module.suburban_addressing.networks.management.base, local.suburban_imac_ipv6_host)
  monitoring_host_ipv6_route = format(local.ipv6_host_route_format, module.collingwood_addressing.networks.vmnet.base, local.monitoring_host_ipv6_id)
  monitoring_default_routes = {
    host = {
      network = local.monitoring_host_ipv6_route
      comment = local.monitoring_host_route_comment
    }
    services = {
      network = local.monitoring_service_cidr
      comment = local.monitoring_service_route_comment
    }
  }

  oidc_saas_apps = merge([
    for manifest in values(local.sso_manifests) : {
      for key, app in lookup(manifest, local.sso_oidc_key, local.sso_empty_map) :
      key => {
        name                             = app.name
        grant_types                      = lookup(local.saas_grant_profiles, app.grant_type, local.saas_lookup_default).grant_types
        allow_pkce_without_client_secret = lookup(local.saas_grant_profiles, app.grant_type, local.saas_lookup_default).allow_pkce_without_client_secret
        redirect_uris                    = app.redirect_uris
        secret_path                      = app.secret_path
      }
    }
  ]...)

  oidc_saas_secret_payloads = {
    for key, app in cloudflare_zero_trust_access_application.oidc_saas :
    key => jsonencode({
      client_id     = app.saas_app.client_id
      client_secret = app.saas_app.client_secret
      issuer_url    = format(local.saas_oidc_issuer_format, local.cloudflare_zero_trust_team_domain, app.saas_app.client_id)
    })
  }

  sso_self_hosted_apps = merge([
    for manifest in values(local.sso_manifests) :
    lookup(manifest, local.sso_self_hosted_key, local.sso_empty_map)
  ]...)

  sso_self_hosted_bypass_apps = merge([
    for manifest in values(local.sso_manifests) :
    lookup(manifest, local.sso_self_hosted_bypass_key, local.sso_empty_map)
  ]...)

  sso_aud_exports = merge([
    for manifest in values(local.sso_manifests) :
    lookup(manifest, local.sso_aud_exports_key, local.sso_empty_map)
  ]...)

  sso_self_hosted_auds = {
    for key, app in cloudflare_zero_trust_access_application.sso_self_hosted :
    key => app.aud
  }

  sso_aud_export_payloads = {
    for export_key, _ in local.sso_aud_exports :
    export_key => jsonencode(merge(
      {
        team_domain = local.cloudflare_zero_trust_team_domain
      },
      {
        for app_key, app in local.sso_self_hosted_apps :
        app_key => lookup(local.sso_self_hosted_auds, app_key, local.saas_lookup_default)
        if lookup(app, local.sso_aud_export_field, local.saas_lookup_default) == export_key
      },
    ))
  }

  host_tunnel_members = merge([
    for manifest in values(local.sso_manifests) :
    lookup(manifest, local.sso_host_tunnel_key, local.sso_empty_map)
  ]...)

  host_tunnel_names = merge([
    for member in values(local.host_tunnel_members) : {
      (member.site) = member.tunnel_name
    }
  ]...)

  site_host_tunnel_ids = {
    for site, tunnel in cloudflare_zero_trust_tunnel_cloudflared.site_hosts :
    site => tunnel.id
  }

  site_host_tunnel_ingress = {
    for site in keys(local.host_tunnel_names) :
    site => concat(
      [
        for member in values(local.host_tunnel_members) : {
          hostname       = member.hostname
          service        = member.service
          origin_request = { no_tls_verify = local.host_tunnel_no_tls_verify }
        }
        if member.site == site
      ],
      [
        {
          service = local.host_tunnel_fallback_service
        },
      ],
    )
  }

  site_host_tunnel_tokens = {
    for site, token in data.cloudflare_zero_trust_tunnel_cloudflared_token.site_hosts :
    site => token.token
  }

  host_tunnel_token_payloads = {
    for key, member in local.host_tunnel_members :
    key => jsonencode({
      value = lookup(local.site_host_tunnel_tokens, member.site, local.host_lookup_default)
    })
  }

  ssh_targets = merge([
    for manifest in values(local.sso_manifests) :
    lookup(manifest, local.sso_ssh_target_key, local.sso_empty_map)
  ]...)

  ssh_target_hostnames = sort([
    for target in values(local.ssh_targets) : target.hostname
  ])

  warp_include = concat([
    { address = local.suburban_ipv6_block, description = local.suburban_ipv6_description },
    { address = local.suburban_ipv4_block, description = local.suburban_ipv4_description },
    { address = local.warp_device_cidr, description = local.warp_device_description },
    { address = local.monitoring_host_ipv6_route, description = local.monitoring_host_description },
    { address = local.monitoring_service_cidr, description = local.monitoring_service_description },
    ], [
    for route in local.tack_static_routes : {
      address     = route
      description = local.tack_static_route_label
    }
  ], [{ host = local.warp_access_host }])
}
