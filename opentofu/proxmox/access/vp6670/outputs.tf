# This file exports critical Proxmox access prefixes that Terrakube OPA policies inspect to gate control-plane permission changes on vp6670.

output "maintenance_critical_resources" {
  description = "Critical Proxmox automation user, control-plane pool, and host or SR-IOV token resources on vp6670."
  value = {
    maintenance_class = "control_credentials"
    instance_prefixes = [
      "module.access.proxmox_virtual_environment_user.automation",
      "module.access.proxmox_virtual_environment_pool.pool[\"control-plane\"]",
      "module.access.proxmox_acl.user",
      "module.access.proxmox_user_token.token[\"host\"]",
      "module.access.proxmox_user_token.token[\"sriov\"]",
      "module.access.proxmox_user_token.token[\"pool-control-plane\"]",
      "module.access.proxmox_acl.token[\"host/",
      "module.access.proxmox_acl.token[\"sriov/",
      "module.access.proxmox_acl.token[\"pool-control-plane/",
      "module.access.vault_kv_secret_v2.token[\"host\"]",
      "module.access.vault_kv_secret_v2.token[\"sriov\"]",
      "module.access.vault_kv_secret_v2.token[\"pool-control-plane\"]",
    ]
  }
}
