# This file wires shared contracts, host idrac-proxy manifests, cloudflared-k8s, and derived Helm values and ingress maps.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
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
    helm_release.idrac_proxy,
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
  aud_map                      = data.vault_kv_secret_v2.cloudflare_access_aud.data
  tunnel_target                = "${cloudflare_zero_trust_tunnel_cloudflared.idrac_proxy.id}${local.tunnel_domain_suffix}"

  hosts_root = format(local.path_join_format, path.module, local.hosts_dir)

  idrac_target_manifests = [
    for rel_path in sort(fileset(local.hosts_root, local.target_manifest_glob)) :
    yamldecode(file(format(local.path_join_format, local.hosts_root, rel_path)))
  ]

  idrac_targets = {
    for manifest in local.idrac_target_manifests :
    manifest.key => manifest
  }

  idrac_password_data = {
    for key, secret in ephemeral.vault_kv_secret_v2.idrac_password :
    lookup(local.idrac_targets, key, local.lookup_default).password_env => trimspace(tostring(secret.data.value))
  }

  idrac_hostnames = {
    for key, target in local.idrac_targets :
    key => target.public_host
  }

  proxy_targets = [
    for key in sort(keys(local.idrac_targets)) : {
      public_host          = lookup(local.idrac_targets, key, local.lookup_default).public_host
      upstream_url         = lookup(local.idrac_targets, key, local.lookup_default).upstream_url
      audience             = trimspace(tostring(lookup(local.aud_map, key, local.lookup_default)))
      username             = lookup(local.idrac_targets, key, local.lookup_default).username
      password_env         = lookup(local.idrac_targets, key, local.lookup_default).password_env
      ui_flavor            = lookup(local.idrac_targets, key, local.lookup_default).ui_flavor
      insecure_skip_verify = lookup(local.idrac_targets, key, local.lookup_default).insecure_skip_verify
    }
  ]

  helm_values_yaml = yamlencode({
    fullnameOverride = local.fullname_override
    replicaCount     = local.replicas
    image = {
      repository = local.image_repository
      tag        = local.image_tag
      pullPolicy = local.image_pull_policy
    }
    service = {
      port = local.service_port
    }
    teamDomain            = local.team_domain
    listenAddr            = local.listen_addr
    credentialsSecretName = one(kubernetes_secret_v1.idrac_proxy.metadata).name
    credentialsRevision   = local.secret_revision
    targets               = local.proxy_targets
  })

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
