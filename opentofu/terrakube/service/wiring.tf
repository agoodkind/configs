# This file wires shared contracts, cloudflared, and merged secret maps for terrakube/service.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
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
  cloudflare_mesh_image        = module.artifacts.cloudflare_mesh_image
  k8s_cluster_ca_certificate   = trimspace(ephemeral.onepassword_item.k8s_cluster_ca.password)
  k8s_deployer_token           = trimspace(ephemeral.onepassword_item.k8s_deployer_token.password)
  cloudflare_service_api_token = trimspace(ephemeral.onepassword_item.cloudflare_service_api_token.password)
  terrakube_wildcard_hostname  = format(local.wildcard_domain_format, module.terrakube_contracts.domain)
  terrakube_cert_hosts         = [module.contracts.cloudflare_zones.goodkind_io.domain, local.terrakube_wildcard_hostname]
  terrakube_tunnel_target      = "${cloudflare_zero_trust_tunnel_cloudflared.terrakube.id}${local.tunnel_domain_suffix}"
  secrets_url                  = format(local.secrets_url_format, module.secrets_contracts.hostname)

  terrakube_secrets = merge(local.base_terrakube_secrets, {
    terrakube-api-secrets      = merge(local.api_storage_credentials, local.api_secret_values)
    terrakube-registry-secrets = merge(local.api_storage_credentials, local.registry_secret_values)
  })
}
