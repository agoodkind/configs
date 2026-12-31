# This file imports existing ordinary workspace OpenBao policies, AppRoles, and KV credential entries into secrets/workspaces during state transfer.

import {
  to = vault_policy.workspace["idrac-proxy-service"]
  id = "workspace-idrac-proxy-service"
}

import {
  to = vault_approle_auth_backend_role.workspace["idrac-proxy-service"]
  id = "auth/approle/role/idrac-proxy-service"
}

import {
  to = vault_kv_secret_v2.workspace_approle["idrac-proxy-service"]
  id = "secret/data/terrakube_workspaces/idrac-proxy-service"
}

import {
  to = vault_policy.workspace["kubernetes-monitoring-collingwood"]
  id = "workspace-kubernetes-monitoring-collingwood"
}

import {
  to = vault_approle_auth_backend_role.workspace["kubernetes-monitoring-collingwood"]
  id = "auth/approle/role/kubernetes-monitoring-collingwood"
}

import {
  to = vault_kv_secret_v2.workspace_approle["kubernetes-monitoring-collingwood"]
  id = "secret/data/terrakube_workspaces/kubernetes-monitoring-collingwood"
}

import {
  to = vault_policy.workspace["kubernetes-storage-collingwood"]
  id = "workspace-kubernetes-storage-collingwood"
}

import {
  to = vault_approle_auth_backend_role.workspace["kubernetes-storage-collingwood"]
  id = "auth/approle/role/kubernetes-storage-collingwood"
}

import {
  to = vault_kv_secret_v2.workspace_approle["kubernetes-storage-collingwood"]
  id = "secret/data/terrakube_workspaces/kubernetes-storage-collingwood"
}

import {
  to = vault_policy.workspace["kubernetes-storage-suburban"]
  id = "workspace-kubernetes-storage-suburban"
}

import {
  to = vault_approle_auth_backend_role.workspace["kubernetes-storage-suburban"]
  id = "auth/approle/role/kubernetes-storage-suburban"
}

import {
  to = vault_kv_secret_v2.workspace_approle["kubernetes-storage-suburban"]
  id = "secret/data/terrakube_workspaces/kubernetes-storage-suburban"
}

import {
  to = vault_policy.workspace["kubernetes-tack-prod-collingwood"]
  id = "workspace-kubernetes-tack-prod-collingwood"
}

import {
  to = vault_approle_auth_backend_role.workspace["kubernetes-tack-prod-collingwood"]
  id = "auth/approle/role/kubernetes-tack-prod-collingwood"
}

import {
  to = vault_kv_secret_v2.workspace_approle["kubernetes-tack-prod-collingwood"]
  id = "secret/data/terrakube_workspaces/kubernetes-tack-prod-collingwood"
}

import {
  to = vault_policy.workspace["kubernetes-tack-qa-suburban"]
  id = "workspace-kubernetes-tack-qa-suburban"
}

import {
  to = vault_approle_auth_backend_role.workspace["kubernetes-tack-qa-suburban"]
  id = "auth/approle/role/kubernetes-tack-qa-suburban"
}

import {
  to = vault_kv_secret_v2.workspace_approle["kubernetes-tack-qa-suburban"]
  id = "secret/data/terrakube_workspaces/kubernetes-tack-qa-suburban"
}

import {
  to = vault_policy.workspace["monitoring-service"]
  id = "workspace-monitoring-service"
}

import {
  to = vault_approle_auth_backend_role.workspace["monitoring-service"]
  id = "auth/approle/role/monitoring-service"
}

import {
  to = vault_kv_secret_v2.workspace_approle["monitoring-service"]
  id = "secret/data/terrakube_workspaces/monitoring-service"
}

import {
  to = vault_policy.workspace["p8z68"]
  id = "workspace-p8z68"
}

import {
  to = vault_approle_auth_backend_role.workspace["p8z68"]
  id = "auth/approle/role/p8z68"
}

import {
  to = vault_kv_secret_v2.workspace_approle["p8z68"]
  id = "secret/data/terrakube_workspaces/p8z68"
}

import {
  to = vault_policy.workspace["proxmox-access-p8z68"]
  id = "workspace-proxmox-access-p8z68"
}

import {
  to = vault_approle_auth_backend_role.workspace["proxmox-access-p8z68"]
  id = "auth/approle/role/proxmox-access-p8z68"
}

import {
  to = vault_kv_secret_v2.workspace_approle["proxmox-access-p8z68"]
  id = "secret/data/terrakube_workspaces/proxmox-access-p8z68"
}

import {
  to = vault_policy.workspace["proxmox-access-r640"]
  id = "workspace-proxmox-access-r640"
}

import {
  to = vault_approle_auth_backend_role.workspace["proxmox-access-r640"]
  id = "auth/approle/role/proxmox-access-r640"
}

import {
  to = vault_kv_secret_v2.workspace_approle["proxmox-access-r640"]
  id = "secret/data/terrakube_workspaces/proxmox-access-r640"
}

import {
  to = vault_policy.workspace["proxmox-access-xr11"]
  id = "workspace-proxmox-access-xr11"
}

import {
  to = vault_approle_auth_backend_role.workspace["proxmox-access-xr11"]
  id = "auth/approle/role/proxmox-access-xr11"
}

import {
  to = vault_kv_secret_v2.workspace_approle["proxmox-access-xr11"]
  id = "secret/data/terrakube_workspaces/proxmox-access-xr11"
}

import {
  to = vault_policy.workspace["r640"]
  id = "workspace-r640"
}

import {
  to = vault_approle_auth_backend_role.workspace["r640"]
  id = "auth/approle/role/r640"
}

import {
  to = vault_kv_secret_v2.workspace_approle["r640"]
  id = "secret/data/terrakube_workspaces/r640"
}

import {
  to = vault_policy.workspace["seaweedfs-collingwood"]
  id = "workspace-seaweedfs-collingwood"
}

import {
  to = vault_approle_auth_backend_role.workspace["seaweedfs-collingwood"]
  id = "auth/approle/role/seaweedfs-collingwood"
}

import {
  to = vault_kv_secret_v2.workspace_approle["seaweedfs-collingwood"]
  id = "secret/data/terrakube_workspaces/seaweedfs-collingwood"
}

import {
  to = vault_policy.workspace["seaweedfs-suburban"]
  id = "workspace-seaweedfs-suburban"
}

import {
  to = vault_approle_auth_backend_role.workspace["seaweedfs-suburban"]
  id = "auth/approle/role/seaweedfs-suburban"
}

import {
  to = vault_kv_secret_v2.workspace_approle["seaweedfs-suburban"]
  id = "secret/data/terrakube_workspaces/seaweedfs-suburban"
}

import {
  to = vault_policy.workspace["secrets-sso"]
  id = "workspace-secrets-sso"
}

import {
  to = vault_approle_auth_backend_role.workspace["secrets-sso"]
  id = "auth/approle/role/secrets-sso"
}

import {
  to = vault_kv_secret_v2.workspace_approle["secrets-sso"]
  id = "secret/data/terrakube_workspaces/secrets-sso"
}

import {
  to = vault_policy.workspace["shared-apt"]
  id = "workspace-shared-apt"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-apt"]
  id = "auth/approle/role/shared-apt"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-apt"]
  id = "secret/data/terrakube_workspaces/shared-apt"
}

import {
  to = vault_policy.workspace["shared-cloudflare-dns"]
  id = "workspace-shared-cloudflare-dns"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-cloudflare-dns"]
  id = "auth/approle/role/shared-cloudflare-dns"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-cloudflare-dns"]
  id = "secret/data/terrakube_workspaces/shared-cloudflare-dns"
}

import {
  to = vault_policy.workspace["shared-cloudflare-r2"]
  id = "workspace-shared-cloudflare-r2"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-cloudflare-r2"]
  id = "auth/approle/role/shared-cloudflare-r2"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-cloudflare-r2"]
  id = "secret/data/terrakube_workspaces/shared-cloudflare-r2"
}

import {
  to = vault_policy.workspace["shared-cloudflare-tokens"]
  id = "workspace-shared-cloudflare-tokens"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-cloudflare-tokens"]
  id = "auth/approle/role/shared-cloudflare-tokens"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-cloudflare-tokens"]
  id = "secret/data/terrakube_workspaces/shared-cloudflare-tokens"
}

import {
  to = vault_policy.workspace["shared-cloudflare-waf"]
  id = "workspace-shared-cloudflare-waf"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-cloudflare-waf"]
  id = "auth/approle/role/shared-cloudflare-waf"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-cloudflare-waf"]
  id = "secret/data/terrakube_workspaces/shared-cloudflare-waf"
}

import {
  to = vault_policy.workspace["shared-cloudflare-waf-silver-flare"]
  id = "workspace-shared-cloudflare-waf-silver-flare"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-cloudflare-waf-silver-flare"]
  id = "auth/approle/role/shared-cloudflare-waf-silver-flare"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-cloudflare-waf-silver-flare"]
  id = "secret/data/terrakube_workspaces/shared-cloudflare-waf-silver-flare"
}

import {
  to = vault_policy.workspace["shared-cloudflare-zero-trust"]
  id = "workspace-shared-cloudflare-zero-trust"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-cloudflare-zero-trust"]
  id = "auth/approle/role/shared-cloudflare-zero-trust"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-cloudflare-zero-trust"]
  id = "secret/data/terrakube_workspaces/shared-cloudflare-zero-trust"
}

import {
  to = vault_policy.workspace["shared-google-workspace"]
  id = "workspace-shared-google-workspace"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-google-workspace"]
  id = "auth/approle/role/shared-google-workspace"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-google-workspace"]
  id = "secret/data/terrakube_workspaces/shared-google-workspace"
}

import {
  to = vault_policy.workspace["shared-tailscale"]
  id = "workspace-shared-tailscale"
}

import {
  to = vault_approle_auth_backend_role.workspace["shared-tailscale"]
  id = "auth/approle/role/shared-tailscale"
}

import {
  to = vault_kv_secret_v2.workspace_approle["shared-tailscale"]
  id = "secret/data/terrakube_workspaces/shared-tailscale"
}

import {
  to = vault_policy.workspace["tack-prod"]
  id = "workspace-tack-prod"
}

import {
  to = vault_approle_auth_backend_role.workspace["tack-prod"]
  id = "auth/approle/role/tack-prod"
}

import {
  to = vault_kv_secret_v2.workspace_approle["tack-prod"]
  id = "secret/data/terrakube_workspaces/tack-prod"
}

import {
  to = vault_policy.workspace["tack-qa"]
  id = "workspace-tack-qa"
}

import {
  to = vault_approle_auth_backend_role.workspace["tack-qa"]
  id = "auth/approle/role/tack-qa"
}

import {
  to = vault_kv_secret_v2.workspace_approle["tack-qa"]
  id = "secret/data/terrakube_workspaces/tack-qa"
}

import {
  to = vault_policy.workspace["xr11"]
  id = "workspace-xr11"
}

import {
  to = vault_approle_auth_backend_role.workspace["xr11"]
  id = "auth/approle/role/xr11"
}

import {
  to = vault_kv_secret_v2.workspace_approle["xr11"]
  id = "secret/data/terrakube_workspaces/xr11"
}
