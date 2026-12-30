# This file reads ephemeral OpenBao credentials and provisions write-only SMTP2GO users and Kubernetes secrets that monitoring/service workloads consume.

locals {
  namespace                         = "monitoring"
  k8s_deployer_token_path           = "kubernetes_monitoring_collingwood/monitoring-deployer-token"
  cloudflare_service_api_token_path = "monitoring_service/cloudflare-service-api-token"
  cloudflare_oidc_client_path       = "monitoring_service/cloudflare-oidc-client"
  smtp2go_api_key_path              = "smtp2go_shared/api-key"
  password_length                   = 32
  password_special                  = false
  secret_revision                   = 1
  alertmanager_smtp_username        = "alertmanager-monitoring-collingwood"
  alertmanager_smtp_from_local      = "alertmanager-monitoring"
  alertmanager_smtp_secret_name     = "alertmanager-smtp"
  alertmanager_smtp_secret_key      = "password"
  grafana_smtp_username             = "grafana-monitoring-collingwood"
  grafana_smtp_from_local           = "grafana-monitoring"
  grafana_admin_user                = "admin"
  grafana_admin_secret_name         = "grafana-admin"
  grafana_env_secret_name           = "grafana-env"
  email_address_format              = "%s@%s"
  smarthost_format                  = "%s:%s"
  alert_recipient                   = "alex@goodkind.io"
}

ephemeral "vault_kv_secret_v2" "k8s_deployer_token" {
  mount = local.secrets_kv_mount
  name  = local.k8s_deployer_token_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_service_api_token" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_service_api_token_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_oidc_client" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_oidc_client_path
}

ephemeral "vault_kv_secret_v2" "smtp2go_api_key" {
  mount = local.secrets_kv_mount
  name  = local.smtp2go_api_key_path
}

ephemeral "random_password" "clickhouse_collector" {
  length  = local.password_length
  special = local.password_special
}

ephemeral "random_password" "clickhouse_app" {
  length  = local.password_length
  special = local.password_special
}

ephemeral "random_password" "mongodb" {
  length  = local.password_length
  special = local.password_special
}

ephemeral "random_password" "hyperdx_api_key" {
  length  = local.password_length
  special = local.password_special
}

ephemeral "random_password" "alertmanager_smtp" {
  length  = local.password_length
  special = local.password_special
}

ephemeral "random_password" "grafana_admin" {
  length  = local.password_length
  special = local.password_special
}

ephemeral "random_password" "grafana_smtp" {
  length  = local.password_length
  special = local.password_special
}

resource "smtp2go_user" "alertmanager" {
  username            = local.alertmanager_smtp_username
  password_wo         = ephemeral.random_password.alertmanager_smtp.result
  password_wo_version = local.secret_revision
}

resource "smtp2go_user" "grafana" {
  username            = local.grafana_smtp_username
  password_wo         = ephemeral.random_password.grafana_smtp.result
  password_wo_version = local.secret_revision
}

resource "kubernetes_secret_v1" "alertmanager_smtp" {
  metadata {
    name      = local.alertmanager_smtp_secret_name
    namespace = local.namespace
  }

  data_wo = {
    (local.alertmanager_smtp_secret_key) = ephemeral.random_password.alertmanager_smtp.result
  }
  data_wo_revision = local.secret_revision

  depends_on = [smtp2go_user.alertmanager]
}

resource "kubernetes_secret_v1" "grafana_admin" {
  metadata {
    name      = local.grafana_admin_secret_name
    namespace = local.namespace
  }

  data_wo = {
    admin-user     = local.grafana_admin_user
    admin-password = ephemeral.random_password.grafana_admin.result
  }
  data_wo_revision = local.secret_revision
}

resource "kubernetes_secret_v1" "grafana_env" {
  metadata {
    name      = local.grafana_env_secret_name
    namespace = local.namespace
  }

  data_wo = {
    GF_AUTH_GENERIC_OAUTH_AUTH_URL      = local.grafana_oidc_auth_url
    GF_AUTH_GENERIC_OAUTH_TOKEN_URL     = local.grafana_oidc_token_url
    GF_AUTH_GENERIC_OAUTH_API_URL       = local.grafana_oidc_userinfo_url
    GF_AUTH_GENERIC_OAUTH_CLIENT_ID     = local.cloudflare_oidc_client_id
    GF_AUTH_GENERIC_OAUTH_CLIENT_SECRET = local.cloudflare_oidc_client_secret
    GF_SMTP_PASSWORD                    = ephemeral.random_password.grafana_smtp.result
    CLICKHOUSE_APP_PASSWORD             = ephemeral.random_password.clickhouse_app.result
  }
  data_wo_revision = local.secret_revision

  depends_on = [smtp2go_user.grafana]
}
