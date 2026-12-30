# This file wires shared contracts, site addressing subnets, and rendered Tailscale policy JSON for shared/tailscale.

module "contracts" {
  source = "../../modules/contracts/global"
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

locals {
  tailnet                       = module.contracts.root_domain
  secrets_kv_mount              = module.secrets_contracts.kv_mount
  vault_role_id                 = trimspace(var.vault_role_id)
  vault_secret_id               = trimspace(var.vault_secret_id)
  tailscale_oauth_client_id     = trimspace(tostring(ephemeral.vault_kv_secret_v2.tailscale_oauth.data.client_id))
  tailscale_oauth_client_secret = trimspace(tostring(ephemeral.vault_kv_secret_v2.tailscale_oauth.data.client_secret))

  collingwood_vmnet_cidr      = module.collingwood_addressing.networks.vmnet.cidr
  collingwood_management_cidr = module.collingwood_addressing.networks.management.cidr
  suburban_site_block         = module.suburban_addressing.site_block
  suburban_ipv4_block         = module.suburban_addressing.ipv4_block
  suburban_management_cidr    = module.suburban_addressing.networks.management.cidr
  suburban_vmnet_cidr         = module.suburban_addressing.networks.vmnet.cidr
  monitoring_otel_cidr = format(
    local.monitoring_host_cidr_fmt,
    module.collingwood_addressing.networks.vmnet.base,
    local.monitoring_otel_host_id,
  )

  auto_approved_routes = {
    for cidr in [
      local.collingwood_vmnet_cidr,
      local.collingwood_management_cidr,
      local.suburban_site_block,
      local.suburban_ipv4_block,
    ] :
    cidr => [local.router_tag]
  }

  rendered_policy_json = templatefile(format(local.path_join_format, path.module, local.policy_template_path), {
    router_tag                = local.router_tag
    auto_approved_routes      = local.auto_approved_routes
    collingwood_vmnet_cidr    = local.collingwood_vmnet_cidr
    suburban_management_cidr  = local.suburban_management_cidr
    suburban_management_ports = local.suburban_management_ports
    suburban_vmnet_cidr       = local.suburban_vmnet_cidr
    suburban_vmnet_ports      = local.suburban_vmnet_ports
    monitoring_otel_cidr      = local.monitoring_otel_cidr
    monitoring_otlp_ports     = local.monitoring_otlp_ports
    monitoring_syslog_ports   = local.monitoring_syslog_ports
    member_autogroup          = local.member_autogroup
    self_autogroup            = local.self_autogroup
    ssh_users                 = local.ssh_users
  })
}
