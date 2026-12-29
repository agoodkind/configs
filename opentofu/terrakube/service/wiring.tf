# This file wires shared contracts, cloudflared, and merged secret maps for terrakube/service.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "executor_placement" {
  source = "../../modules/contracts/kubernetes/infra-executors"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "sso_oidc_contracts" {
  source = "../../modules/contracts/sso-oidc"
}

module "artifacts" {
  source = "../../modules/configuration/artifacts"
}

module "cloudflared_connector" {
  source = "../../modules/platform/cloudflared-k8s"

  namespace     = local.namespace
  name          = local.cloudflared_name
  image         = local.images.cloudflared
  replicas      = local.cloudflared_connector_count
  token         = data.cloudflare_zero_trust_tunnel_cloudflared_token.terrakube.token
  token_version = local.cloudflared_token_version

  depends_on = [
    helm_release.terrakube,
    kubernetes_deployment_v1.proxy,
    cloudflare_zero_trust_tunnel_cloudflared_config.terrakube,
  ]
}

locals {
  executor_worker = module.executor_placement.worker

  secrets_kv_mount             = module.secrets_contracts.kv_mount
  admin_group                  = module.sso_oidc_contracts.admin_group
  vault_role_id                = trimspace(var.vault_role_id)
  vault_secret_id              = trimspace(var.vault_secret_id)
  cloudflare_mesh_image        = module.artifacts.cloudflare_mesh_image
  cloudflare_mesh_vnet_id      = data.cloudflare_zero_trust_tunnel_cloudflared_virtual_network.automation.id
  k8s_cluster_ca_certificate   = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_cluster_ca.data.value))
  k8s_deployer_token           = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_deployer_token.data.value))
  cloudflare_service_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_service_api_token.data.value))
  terrakube_wildcard_hostname  = format(local.wildcard_domain_format, module.terrakube_contracts.domain)
  terrakube_cert_hosts         = [module.contracts.cloudflare_zones.goodkind_io.domain, local.terrakube_wildcard_hostname]
  terrakube_tunnel_target      = "${cloudflare_zero_trust_tunnel_cloudflared.terrakube.id}${local.tunnel_domain_suffix}"

  terrakube_secrets = merge(local.base_terrakube_secrets, {
    terrakube-api-secrets      = merge(local.api_storage_credentials, local.api_secret_values)
    terrakube-registry-secrets = merge(local.api_storage_credentials, local.registry_secret_values)
  })
}
