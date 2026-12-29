# This file wires shared contracts, Suburban host inventory, discovered seaweedfs-access.yaml manifests, and platform/seaweedfs for seaweedfs/suburban.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "site" {
  source      = "../../sites/suburban"
  root_domain = module.contracts.root_domain
}

module "cluster_contract" {
  source = "../../modules/contracts/kubernetes/storage/suburban"

  vmnet_domain = module.site.networks.vmnet.domain
}

module "inventory" {
  source = "../../hosts/suburban/p8z68"
}

locals {
  secrets_kv_mount   = module.secrets_contracts.kv_mount
  vault_role_id      = trimspace(var.vault_role_id)
  vault_secret_id    = trimspace(var.vault_secret_id)
  proxmox_api_token  = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
  k8s_deployer_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_deployer_token.data.value))
  host               = module.inventory.host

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

  k8s_s3_config_version_string = tostring(local.k8s_s3_config_version)

  pveguest_nodes = {
    (local.host.pveguest_node_key) = {
      endpoint  = local.host.api_endpoint
      api_token = local.proxmox_api_token
      insecure  = local.proxmox_tls_insecure
      node_name = local.host.proxmox_node
    }
  }
}
