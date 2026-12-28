# This file wires shared contracts, r640 and xr11 host modules, cloudflared-k8s, and derived idrac-proxy config and ingress maps.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "r640_host" {
  source = "../../hosts/collingwood/r640/host"
}

module "xr11_host" {
  source = "../../hosts/collingwood/xr11/host"
}

module "cloudflared_connector" {
  source = "../../modules/platform/cloudflared-k8s"

  namespace     = local.namespace
  name          = local.cloudflared_name
  image         = local.cloudflared_image
  replicas      = local.cloudflared_connector_count
  token         = data.cloudflare_zero_trust_tunnel_cloudflared_token.idrac_proxy.token
  token_version = local.cloudflared_token_version

  depends_on = [
    kubernetes_deployment_v1.idrac_proxy,
    cloudflare_zero_trust_tunnel_cloudflared_config.idrac_proxy,
  ]
}

locals {
  secrets_kv_mount             = module.secrets_contracts.kv_mount
  vault_role_id                = trimspace(var.vault_role_id)
  vault_secret_id              = trimspace(var.vault_secret_id)
  k8s_cluster_ca_certificate   = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_cluster_ca.data.value))
  k8s_deployer_token           = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_deployer_token.data.value))
  cloudflare_service_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_service_api_token.data.value))
  r640_idrac_password          = trimspace(tostring(ephemeral.vault_kv_secret_v2.r640_idrac_password.data.value))
  xr11_idrac_password          = trimspace(tostring(ephemeral.vault_kv_secret_v2.xr11_idrac_password.data.value))
  aud_map                      = data.vault_kv_secret_v2.cloudflare_access_aud.data
  r640_aud                     = trimspace(tostring(lookup(local.aud_map, local.r640_aud_key, local.lookup_default)))
  xr11_aud                     = trimspace(tostring(lookup(local.aud_map, local.xr11_aud_key, local.lookup_default)))
  tunnel_target                = "${cloudflare_zero_trust_tunnel_cloudflared.idrac_proxy.id}${local.tunnel_domain_suffix}"

  idrac_password_data = {
    (local.r640_env_key) = local.r640_idrac_password
    (local.xr11_env_key) = local.xr11_idrac_password
  }

  idrac_hostnames = {
    (local.r640_aud_key) = module.r640_host.public_idrac_fqdn
    (local.xr11_aud_key) = module.xr11_host.public_idrac_fqdn
  }

  config_json = jsonencode({
    team_domain = local.team_domain
    listen_addr = local.listen_addr
    targets = [
      {
        public_host          = module.r640_host.public_idrac_fqdn
        upstream_url         = local.r640_idrac_origin
        audience             = local.r640_aud
        username             = local.idrac_username
        password_env         = local.r640_env_key
        insecure_skip_verify = local.idrac_insecure_skip_verify
      },
      {
        public_host          = module.xr11_host.public_idrac_fqdn
        upstream_url         = local.xr11_idrac_origin
        audience             = local.xr11_aud
        username             = local.idrac_username
        password_env         = local.xr11_env_key
        insecure_skip_verify = local.idrac_insecure_skip_verify
      },
    ]
  })

  config_sha256 = sha256(local.config_json)

  tunnel_ingress_rules = concat(
    [
      for hostname in sort(values(local.idrac_hostnames)) : {
        hostname       = hostname
        service        = local.origin_service_url
        origin_request = { http_host_header = hostname }
      }
    ],
    [{ service = local.tunnel_fallback }],
  )
}
