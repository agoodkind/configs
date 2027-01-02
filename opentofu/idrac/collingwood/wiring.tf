# This file wires Collingwood host inventories, addressing, OpenBao credentials, and Redfish attribute maps for idrac/collingwood.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "addressing" {
  source = "../../modules/addressing/collingwood"
}

module "r640_host" {
  source = "../../hosts/collingwood/r640/host"
}

module "xr11_host" {
  source = "../../hosts/collingwood/xr11/host"
}

locals {
  secrets_kv_mount    = module.secrets_contracts.kv_mount
  vault_role_id       = trimspace(var.vault_role_id)
  vault_secret_id     = trimspace(var.vault_secret_id)
  r640_idrac_password = trimspace(tostring(ephemeral.vault_kv_secret_v2.r640_idrac_password.data.value))
  xr11_idrac_password = trimspace(tostring(ephemeral.vault_kv_secret_v2.xr11_idrac_password.data.value))
  management_gateway  = format(local.idrac_gateway_format, module.addressing.networks.management.base)

  redfish_servers = {
    (local.idrac_host_key_r640) = {
      user         = local.idrac_username
      password     = local.r640_idrac_password
      endpoint     = format(local.idrac_endpoint_format, module.r640_host.idrac_fqdn)
      ssl_insecure = local.idrac_ssl_insecure
    }
    (local.idrac_host_key_xr11) = {
      user         = local.idrac_username
      password     = local.xr11_idrac_password
      endpoint     = format(local.idrac_endpoint_format, module.xr11_host.idrac_fqdn)
      ssl_insecure = local.idrac_ssl_insecure
    }
  }

  idrac_host_specs = {
    (local.idrac_host_key_r640) = {
      fqdn = module.r640_host.idrac_fqdn
      ipv6 = module.r640_host.idrac_ipv6
    }
    (local.idrac_host_key_xr11) = {
      fqdn = module.xr11_host.idrac_fqdn
      ipv6 = module.xr11_host.idrac_ipv6
    }
  }

  idrac_hosts = {
    for key, spec in local.idrac_host_specs :
    key => {
      attributes = merge(local.idrac_common_attributes, {
        (local.idrac_attr_ipv6_address1)    = spec.ipv6
        (local.idrac_attr_ipv6_gateway)     = local.management_gateway
        (local.idrac_attr_manual_dns_entry) = spec.fqdn
      })
    }
  }
}
