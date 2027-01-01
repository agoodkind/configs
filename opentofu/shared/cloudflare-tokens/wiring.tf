# This file wires global contracts and derived token inputs for shared/cloudflare-tokens.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "codex_test_cache" {
  source = "../../modules/contracts/codex-test-cache"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  service_token_root  = format(local.service_token_path_format, path.module, local.service_token_root_relative)
  service_token_files = fileset(local.service_token_root, local.service_token_glob)

  service_token_configs = {
    for rel_path in local.service_token_files :
    rel_path => jsondecode(file(format(local.service_token_path_format, local.service_token_root, rel_path)))
  }

  service_token_vault_names = {
    for config in values(local.service_token_configs) :
    config.service => config.vault
  }

  service_tokens = {
    for service, vault_name in local.service_token_vault_names :
    service => {
      name          = format(local.service_token_name_format, replace(service, local.service_key_separator, local.token_name_separator))
      secret_path   = format(local.service_token_path_format, vault_name, local.service_token_item_title)
      token_version = lookup(local.service_token_version_overrides, service, local.default_token_version)
    }
  }

  secrets_kv_mount                         = module.secrets_contracts.kv_mount
  vault_role_id                            = trimspace(var.vault_role_id)
  vault_secret_id                          = trimspace(var.vault_secret_id)
  cloudflare_account_token_minter          = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_account_token_minter.data.value))
  tunnel_write_permission_name_encoded     = urlencode(local.tunnel_write_permission_name)
  tunnel_read_permission_name_encoded      = urlencode(local.tunnel_read_permission_name)
  dns_write_permission_name_encoded        = urlencode(local.dns_write_permission_name)
  dns_read_permission_name_encoded         = urlencode(local.dns_read_permission_name)
  ssl_write_permission_name_encoded        = urlencode(local.ssl_write_permission_name)
  ssl_read_permission_name_encoded         = urlencode(local.ssl_read_permission_name)
  r2_item_write_permission_name_encoded    = urlencode(local.r2_item_write_permission_name)
  r2_item_read_permission_name_encoded     = urlencode(local.r2_item_read_permission_name)
  r2_storage_write_permission_name_encoded = urlencode(local.r2_storage_write_permission_name)
  r2_storage_read_permission_name_encoded  = urlencode(local.r2_storage_read_permission_name)
  waf_read_permission_name_encoded         = urlencode(local.waf_read_permission_name)
  waf_write_permission_name_encoded        = urlencode(local.waf_write_permission_name)

  waf_permission_groups = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.waf_read.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.waf_write.result).id },
  ]

  silver_flare_policy_resources = jsonencode({
    (format(local.zone_resource_scope_format, module.contracts.cloudflare_zones.silver_flare_com.id)) = local.resource_scope_wildcard
  })

  silver_flare_waf_payload = jsonencode({ value = cloudflare_account_token.silver_flare_waf.value })

  tunnel_permission_groups = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.tunnel_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.tunnel_read.result).id },
  ]

  zone_read_permission_name_encoded = urlencode(local.zone_read_permission_name)
  acme_vaults = [
    for rel_path in fileset(local.service_token_root, local.acme_token_glob) :
    jsondecode(file(format(local.service_token_path_format, local.service_token_root, rel_path))).vault
  ]
  acme_tokens = {
    for vault in local.acme_vaults : vault => {
      name        = format(local.acme_token_name_format, replace(vault, local.service_key_separator, local.token_name_separator))
      secret_path = format(local.service_token_path_format, vault, local.acme_token_item)
    }
  }
  acme_payloads = {
    for vault, token in cloudflare_account_token.acme :
    vault => jsonencode({ value = token.value })
  }
  acme_permissions = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.zone_read.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.dns_write.result).id },
  ]

  zone_permission_groups = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.dns_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.dns_read.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.ssl_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.ssl_read.result).id },
  ]

  r2_item_permission_groups = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.r2_item_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.r2_item_read.result).id },
  ]

  r2_storage_permission_groups = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.r2_storage_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.r2_storage_read.result).id },
  ]

  account_policy_resources = jsonencode({
    (format(local.account_resource_scope_format, module.contracts.cloudflare_account_id)) = local.resource_scope_wildcard
  })

  zone_policy_resources = jsonencode({
    (format(local.zone_resource_scope_format, module.contracts.cloudflare_zones.goodkind_io.id)) = local.resource_scope_wildcard
  })

  codex_sccache_bucket_policy_resources = jsonencode({
    (format(local.r2_bucket_resource_scope_format, module.contracts.cloudflare_account_id, local.codex_sccache_bucket_name)) = local.resource_scope_wildcard
  })

  codex_test_sccache_bucket_policy_resources = jsonencode({
    (format(local.r2_bucket_resource_scope_format, module.contracts.cloudflare_account_id, module.codex_test_cache.bucket_name)) = local.resource_scope_wildcard
  })

  codex_test_sccache_credentials = jsonencode({
    access_key_id     = cloudflare_account_token.codex_test_sccache_r2.id
    secret_access_key = sha256(cloudflare_account_token.codex_test_sccache_r2.value)
  })

  goodkind_apt_bucket_policy_resources = jsonencode({
    (format(local.r2_bucket_resource_scope_format, module.contracts.cloudflare_account_id, local.goodkind_apt_bucket_name)) = local.resource_scope_wildcard
  })

  goodkind_apt_credentials = jsonencode({
    access_key_id     = cloudflare_account_token.goodkind_apt_r2.id
    secret_access_key = sha256(cloudflare_account_token.goodkind_apt_r2.value)
  })

  cloudflare_r2_payload = jsonencode({
    value = cloudflare_account_token.cloudflare_r2.value
  })

  service_token_payloads = {
    for service, token in cloudflare_account_token.service :
    service => jsonencode({ value = token.value })
  }
}
