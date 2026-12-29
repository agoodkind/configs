# This file wires shared contracts, Collingwood host inventories, discovered seaweedfs-access.yaml manifests, and platform/seaweedfs instances for seaweedfs/collingwood.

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

module "vp6670_inventory" {
  source = "../../hosts/collingwood/vp6670/guests"
}

module "r640_inventory" {
  source = "../../hosts/collingwood/r640/guests"
}

module "seaweedfs" {
  source   = "../../modules/platform/seaweedfs"
  for_each = local.seaweedfs_instances

  guest             = each.value.guest
  identities        = local.s3_identities
  s3_config_version = each.value.s3_config_version
}

locals {
  secrets_kv_mount   = module.secrets_contracts.kv_mount
  vault_role_id      = trimspace(var.vault_role_id)
  vault_secret_id    = trimspace(var.vault_secret_id)
  vp6670_api_token   = trimspace(tostring(ephemeral.vault_kv_secret_v2.vp6670_api_token.data.value))
  r640_api_token     = trimspace(tostring(ephemeral.vault_kv_secret_v2.r640_api_token.data.value))
  k8s_deployer_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_deployer_token.data.value))
  vp6670_host        = module.vp6670_inventory.host
  r640_host          = module.r640_inventory.host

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

  pveguest_nodes = {
    (local.vp6670_host.name) = {
      endpoint  = local.vp6670_host.api_endpoint
      api_token = local.vp6670_api_token
      insecure  = local.proxmox_tls_insecure
    }
    (local.r640_host.name) = {
      endpoint  = local.r640_host.api_endpoint
      api_token = local.r640_api_token
      insecure  = local.proxmox_tls_insecure
    }
  }

  seaweedfs_instances = {
    (local.vp6670_host.name) = {
      guest             = module.vp6670_inventory.guests.seaweedfs
      s3_config_version = local.vp6670_s3_config_version
    }
    (local.r640_host.name) = {
      guest             = lookup(module.r640_inventory.guests, local.r640_guest_name, local.lookup_default)
      s3_config_version = local.r640_s3_config_version
    }
  }
}
