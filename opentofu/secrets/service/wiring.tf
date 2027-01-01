# This file wires global contracts, secrets contracts, cloudflared, and derived Helm release values for secrets/service.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "executor_placement" {
  source = "../../modules/contracts/kubernetes/infra-executors"
}

module "cloudflared" {
  source = "../../modules/platform/cloudflared-k8s"

  namespace     = local.namespace
  name          = local.cloudflared_name
  image         = local.cloudflared_image
  replicas      = local.cloudflared_connector_count
  token         = data.cloudflare_zero_trust_tunnel_cloudflared_token.secrets.token
  token_version = local.cloudflared_token_version

  depends_on = [
    helm_release.secrets,
    cloudflare_zero_trust_tunnel_cloudflared_config.secrets,
  ]
}

locals {
  secrets_hostname             = module.secrets_contracts.hostname
  tunnel_name                  = module.secrets_contracts.tunnel_name
  k8s_cluster_ca_certificate   = trimspace(var.k8s_cluster_ca_certificate)
  k8s_deployer_token           = trimspace(var.k8s_deployer_token)
  cloudflare_service_api_token = trimspace(var.cloudflare_service_api_token)
  tunnel_origin_url            = format(local.tunnel_origin_url_format, local.tunnel_origin_host, local.tunnel_origin_port)
  secrets_tunnel_target        = "${cloudflare_zero_trust_tunnel_cloudflared.secrets.id}${local.tunnel_domain_suffix}"
  secrets_cert_hosts           = [module.contracts.cloudflare_zones.goodkind_io.domain, local.secrets_hostname]

  unseal_secret_values = {
    (local.unseal_secret_key) = trimspace(var.secrets_unseal_key)
  }

  audit_rotation_data = {
    (local.audit_rotation_script) = file(format(local.audit_rotation_format, path.module, local.audit_rotation_script))
  }

  secrets_helm_values = [
    trimspace(templatefile(format(local.template_path_format, path.module, local.secrets_values_template), {
      fullname_override       = local.secrets_fullname
      unseal_env_name         = local.unseal_env_name
      unseal_secret_name      = local.unseal_secret_name
      unseal_secret_key       = local.unseal_secret_key
      unseal_key_id           = local.unseal_key_id
      unseal_revision_key     = local.unseal_revision_key
      unseal_secret_revision  = tostring(local.unseal_secret_revision)
      storage_size            = local.storage_size
      audit_storage_size      = local.audit_storage_size
      audit_rotation_name     = local.audit_rotation_name
      audit_rotation_revision = sha256(jsonencode(local.audit_rotation_data))
      local_storage_class     = local.local_storage_class
      raft_replicas           = local.raft_replicas
      raft_join_address       = local.raft_join_address
      executor_worker         = module.executor_placement.worker
      secrets_hostname        = local.secrets_hostname
      snapshot_schedule       = local.snapshot_schedule
      snapshot_s3_host        = local.snapshot_s3_host
      snapshot_s3_bucket      = local.snapshot_s3_bucket
      snapshot_s3_uri         = local.snapshot_s3_uri
      snapshot_s3_expire_days = local.snapshot_s3_expire_days
      snapshot_bao_auth_path  = local.snapshot_bao_auth_path
      snapshot_bao_role       = local.snapshot_bao_role
      snapshot_s3_secret_path = local.snapshot_s3_secret_path
    })),
  ]
}
