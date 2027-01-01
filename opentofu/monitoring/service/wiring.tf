# This file wires shared contracts, Collingwood monitoring cluster credentials, cloudflared connector, and derived endpoint expressions for monitoring/service.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "monitoring" {
  source      = "../../modules/contracts/monitoring"
  root_domain = module.contracts.root_domain
}

module "telemetry_tls" {
  source = "../../modules/contracts/telemetry-tls"
}

locals {
  telemetry_hostname = module.monitoring.otel_hostname
  grpc_tls_port      = module.telemetry_tls.grpc_port
  http_tls_port      = module.telemetry_tls.http_port
  syslog_tls_port    = module.telemetry_tls.syslog_port
}

module "site" {
  source      = "../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "cluster_contract" {
  source = "../../modules/contracts/kubernetes/monitoring/collingwood"

  vmnet_domain = module.site.networks.vmnet.domain
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "sso_oidc_contracts" {
  source = "../../modules/contracts/sso-oidc"
}

module "cloudflared_connector" {
  source = "../../modules/platform/cloudflared-k8s"

  namespace     = local.namespace
  name          = local.cloudflared_name
  image         = local.cloudflared_image
  replicas      = local.cloudflared_connector_count
  token         = data.cloudflare_zero_trust_tunnel_cloudflared_token.monitoring.token
  token_version = local.cloudflared_token_version

  depends_on = [
    helm_release.clickstack,
    helm_release.grafana,
    cloudflare_zero_trust_tunnel_cloudflared_config.monitoring,
  ]
}

locals {
  secrets_kv_mount               = module.secrets_contracts.kv_mount
  admin_group                    = module.sso_oidc_contracts.admin_group
  shared_vars                    = module.contracts.shared_vars
  vault_role_id                  = trimspace(var.vault_role_id)
  vault_secret_id                = trimspace(var.vault_secret_id)
  k8s_deployer_token             = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_deployer_token.data.value))
  cloudflare_service_api_token   = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_service_api_token.data.value))
  cloudflare_oidc_issuer         = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_oidc_client.data.issuer_url))
  cloudflare_oidc_client_id      = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_oidc_client.data.client_id))
  cloudflare_oidc_client_secret  = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_oidc_client.data.client_secret))
  smtp2go_api_key                = trimspace(tostring(ephemeral.vault_kv_secret_v2.smtp2go_api_key.data.value))
  smtp_smarthost                 = format(local.smarthost_format, local.shared_vars.smtp_host, local.shared_vars.smtp_port)
  alertmanager_smtp_from         = format(local.email_address_format, local.alertmanager_smtp_from_local, module.contracts.root_domain)
  grafana_smtp_from              = format(local.email_address_format, local.grafana_smtp_from_local, module.contracts.root_domain)
  grafana_clickhouse_plugin_spec = format(local.grafana_plugin_spec_format, local.grafana_clickhouse_plugin_name, local.grafana_clickhouse_plugin_version)
  grafana_oidc_auth_url          = "${local.cloudflare_oidc_issuer}${local.grafana_oidc_auth_suffix}"
  grafana_oidc_token_url         = "${local.cloudflare_oidc_issuer}${local.grafana_oidc_token_suffix}"
  grafana_oidc_userinfo_url      = "${local.cloudflare_oidc_issuer}${local.grafana_oidc_userinfo_suffix}"
  monitoring_tunnel_target       = "${cloudflare_zero_trust_tunnel_cloudflared.monitoring.id}${local.tunnel_domain_suffix}"
}
