# This file wires global contracts, Connect hostname contracts, cloudflared, and derived Helm release values for onepassword/connect.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "onepassword_connect_contracts" {
  source      = "../../modules/contracts/onepassword-connect"
  root_domain = module.contracts.root_domain
}

module "cloudflared" {
  source = "../../modules/platform/cloudflared-k8s"

  namespace     = local.namespace
  name          = local.cloudflared_name
  image         = local.cloudflared_image
  replicas      = local.cloudflared_connector_count
  token         = data.cloudflare_zero_trust_tunnel_cloudflared_token.connect.token
  token_version = local.cloudflared_token_version

  depends_on = [
    helm_release.connect,
    cloudflare_zero_trust_tunnel_cloudflared_config.connect,
  ]
}

locals {
  connect_hostname             = module.onepassword_connect_contracts.hostname
  k8s_cluster_ca_certificate   = trimspace(ephemeral.onepassword_item.k8s_cluster_ca.password)
  k8s_deployer_token           = trimspace(ephemeral.onepassword_item.k8s_deployer_token.password)
  cloudflare_service_api_token = trimspace(ephemeral.onepassword_item.cloudflare_service_api_token.password)
  tunnel_origin_url            = format(local.tunnel_origin_url_format, local.tunnel_origin_host, local.tunnel_origin_port)
  connect_tunnel_target        = "${cloudflare_zero_trust_tunnel_cloudflared.connect.id}${local.tunnel_domain_suffix}"
  connect_cert_hosts           = [module.contracts.cloudflare_zones.goodkind_io.domain, local.connect_hostname]

  connect_secret_values = {
    (local.connect_secret_file) = one(ephemeral.onepassword_item.connect_credentials.file).content
  }

  connect_helm_values = [
    yamlencode({
      connect = {
        create          = local.connect_enabled
        applicationName = local.connect_app_name
        serviceType     = local.connect_service_type
        credentialsName = local.connect_secret_name
        credentialsKey  = local.connect_secret_file
        api             = { httpPort = local.connect_api_port }
        podAnnotations = {
          (local.connect_revision_key) = tostring(local.connect_secret_revision)
        }
      }
      operator = { create = local.connect_operator_enable }
    }),
  ]
}
