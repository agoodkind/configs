# This file wires shared contracts and host lookups that shared/cloudflare-dns uses to build Cloudflare DNS records.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "monitoring_contracts" {
  source      = "../../modules/contracts/monitoring"
  root_domain = module.contracts.root_domain
}

module "vp6670" {
  source = "../../hosts/collingwood/vp6670/guests"
}

module "vp6670_infra" {
  source = "../../hosts/collingwood/vp6670/infra-guests"
}

module "vp6670_host" {
  source = "../../hosts/collingwood/vp6670/host"
}

module "p8z68" {
  source = "../../hosts/suburban/p8z68"
}

module "collingwood" {
  source      = "../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "suburban" {
  source      = "../../sites/suburban"
  root_domain = module.contracts.root_domain
}

module "collingwood_addressing" {
  source = "../../modules/addressing/collingwood"
}

module "suburban_addressing" {
  source = "../../modules/addressing/suburban"
}

module "tack_contracts" {
  source = "../../modules/contracts/tack"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "xr11_host" {
  source = "../../hosts/collingwood/xr11/host"
}

module "r640_host" {
  source = "../../hosts/collingwood/r640/host"
}

module "r640" {
  source = "../../hosts/collingwood/r640/guests"
}

locals {
  cloudflare_zone_ids               = module.contracts.cloudflare_zone_ids
  secrets_kv_mount                  = module.secrets_contracts.kv_mount
  vault_role_id                     = trimspace(var.vault_role_id)
  vault_secret_id                   = trimspace(var.vault_secret_id)
  cloudflare_api_token              = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_api_token.data.value))
  cloudflare_certificates_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_goodkind_io_certificates_api_token.data.value))
  cloudflare_silver_dns_api_token   = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_silver_flare_dns_api_token.data.value))
  cloudflare_tack_dns_api_token     = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_tack_dns_api_token.data.value))
  cloudflare_tunnel_api_token       = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_tunnel_api_token.data.value))
  vp6670_guests                     = merge(module.vp6670.guests, module.vp6670_infra.guests)
  seaweedfs_collingwood_hostname = format(
    local.seaweedfs_dns_format,
    local.seaweedfs_collingwood_prefix,
    module.collingwood.networks.vmnet.domain,
  )
  seaweedfs_collingwood_nodes = {
    storage-k3s-1 = module.r640.guests.storage-k3s-1
    storage-k3s-2 = module.r640.guests.storage-k3s-2
  }
  seaweedfs_suburban_hostname = format(
    local.seaweedfs_dns_format,
    local.seaweedfs_suburban_prefix,
    module.suburban.networks.vmnet.domain,
  )
  seaweedfs_suburban_nodes = {
    storage-qa-k3s-1 = module.p8z68.guests.storage-qa-k3s-1
  }
  infra_collingwood_k3s_flat_hostname = format(
    local.infra_collingwood_k3s_format,
    local.infra_collingwood_k3s_flat_prefix,
    module.collingwood.networks.vmnet.domain,
  )
  storage_collingwood_k3s_flat_hostname = format(
    local.storage_collingwood_k3s_format,
    local.storage_collingwood_k3s_flat_prefix,
    module.collingwood.networks.vmnet.domain,
  )
  storage_collingwood_k3s_servers = {
    storage-k3s-1 = module.r640.guests.storage-k3s-1
    storage-k3s-2 = module.r640.guests.storage-k3s-2
    storage-k3s-3 = module.vp6670.guests.storage-k3s-3
  }
  storage_suburban_k3s_flat_hostname = format(
    local.storage_suburban_k3s_format,
    local.storage_suburban_k3s_flat_prefix,
    module.suburban.networks.vmnet.domain,
  )
  storage_suburban_k3s_servers = {
    storage-qa-k3s-1 = module.p8z68.guests.storage-qa-k3s-1
  }
  monitoring_collingwood_k3s_flat_hostname = format(
    local.monitoring_collingwood_dns_format,
    local.monitoring_collingwood_k3s_flat_prefix,
    module.collingwood.networks.vmnet.domain,
  )
  monitoring_collingwood_otel_hostname = format(
    local.monitoring_collingwood_dns_format,
    local.monitoring_collingwood_otel_flat_prefix,
    module.collingwood.networks.vmnet.domain,
  )
  monitoring_collingwood_k3s_servers = {
    monitoring-k3s-1 = module.r640.guests.monitoring-k3s-1
  }
  monitoring_otel_infra_hostname = module.monitoring_contracts.otel_hostname
  monitoring_otel_infra_targets  = local.monitoring_collingwood_k3s_servers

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

  berylax_ipv6       = format(local.ipv6_host_format, module.collingwood_addressing.networks.management.base, local.berylax_ipv6_host)
  suburban_imac_ipv4 = cidrhost(module.suburban_addressing.networks.management.ipv4_cidr, local.suburban_imac_ipv4_host)
  suburban_imac_ipv6 = format(local.ipv6_host_format, module.suburban_addressing.networks.management.base, local.suburban_imac_ipv6_host)

  sso_host_tunnel_members = merge([
    for manifest in values(local.sso_manifests) :
    lookup(manifest, local.sso_host_tunnel_key, local.sso_empty_map)
  ]...)

  sso_host_tunnel_names = merge([
    for member in values(local.sso_host_tunnel_members) : {
      (member.site) = member.tunnel_name
    }
  ]...)

  sso_host_tunnel_targets = {
    for site, tunnel in data.cloudflare_zero_trust_tunnel_cloudflared.sso_hosts :
    site => format(local.sso_tunnel_target_format, tunnel.id)
  }
}
