# This file wires shared contracts, Collingwood storage cluster contracts, and discovered seaweedfs-collingwood.yaml manifests for seaweedfs/collingwood.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "site" {
  source      = "../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "cluster_contract" {
  source = "../../modules/contracts/kubernetes/storage/collingwood"

  vmnet_domain = module.site.networks.vmnet.domain
}

locals {
  secrets_kv_mount   = module.secrets_contracts.kv_mount
  vault_role_id      = trimspace(var.vault_role_id)
  vault_secret_id    = trimspace(var.vault_secret_id)
  k8s_deployer_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_deployer_token.data.value))

  access_root  = format(local.path_join_format, path.module, local.access_root_relative)
  access_files = fileset(local.access_root, local.access_manifest_glob)

  access_manifests = [
    for rel_path in sort(tolist(local.access_files)) :
    yamldecode(file(format(local.path_join_format, local.access_root, rel_path)))
  ]

  discovered_identities = {
    for identity in flatten([
      for manifest in local.access_manifests :
      lookup(manifest, local.identities_key, local.empty_list)
    ]) :
    identity.name => identity
  }

  s3_identities = [
    for name in sort(keys(local.discovered_identities)) : {
      name       = name
      access_key = trimspace(tostring(lookup(ephemeral.vault_kv_secret_v2.identity_access_key, name, local.lookup_default).data.value))
      secret_key = trimspace(tostring(lookup(ephemeral.vault_kv_secret_v2.identity_secret_key, name, local.lookup_default).data.value))
      actions    = lookup(local.discovered_identities, name, local.lookup_default).actions
    }
  ]

  s3_config_json = jsonencode({
    identities = [
      for identity in local.s3_identities : {
        name = identity.name
        credentials = [
          {
            accessKey = identity.access_key
            secretKey = identity.secret_key
          }
        ]
        actions = identity.actions
      }
    ]
  })

  seaweedfs_master_tolerations_yaml = yamlencode(local.seaweedfs_master_tolerations)
  seaweedfs_r640_node_selector_yaml = yamlencode(local.seaweedfs_r640_node_selector)
  k8s_s3_config_version_string      = tostring(local.k8s_s3_config_version)
}
