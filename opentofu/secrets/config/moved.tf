# This file moves ordinary workspace OpenBao resources to temporary legacy addresses so secrets/config can forget them without destroying live resources.

moved {
  from = vault_policy.workspace["idrac-proxy-service"]
  to   = vault_policy.legacy_workspace["idrac-proxy-service"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["idrac-proxy-service"]
  to   = vault_approle_auth_backend_role.legacy_workspace["idrac-proxy-service"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["idrac-proxy-service"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["idrac-proxy-service"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["idrac-proxy-service"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["idrac-proxy-service"]
}

moved {
  from = vault_policy.workspace["kubernetes-monitoring-collingwood"]
  to   = vault_policy.legacy_workspace["kubernetes-monitoring-collingwood"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["kubernetes-monitoring-collingwood"]
  to   = vault_approle_auth_backend_role.legacy_workspace["kubernetes-monitoring-collingwood"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["kubernetes-monitoring-collingwood"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["kubernetes-monitoring-collingwood"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["kubernetes-monitoring-collingwood"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["kubernetes-monitoring-collingwood"]
}

moved {
  from = vault_policy.workspace["kubernetes-storage-collingwood"]
  to   = vault_policy.legacy_workspace["kubernetes-storage-collingwood"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["kubernetes-storage-collingwood"]
  to   = vault_approle_auth_backend_role.legacy_workspace["kubernetes-storage-collingwood"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["kubernetes-storage-collingwood"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["kubernetes-storage-collingwood"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["kubernetes-storage-collingwood"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["kubernetes-storage-collingwood"]
}

moved {
  from = vault_policy.workspace["kubernetes-storage-suburban"]
  to   = vault_policy.legacy_workspace["kubernetes-storage-suburban"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["kubernetes-storage-suburban"]
  to   = vault_approle_auth_backend_role.legacy_workspace["kubernetes-storage-suburban"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["kubernetes-storage-suburban"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["kubernetes-storage-suburban"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["kubernetes-storage-suburban"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["kubernetes-storage-suburban"]
}

moved {
  from = vault_policy.workspace["kubernetes-tack-prod-collingwood"]
  to   = vault_policy.legacy_workspace["kubernetes-tack-prod-collingwood"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["kubernetes-tack-prod-collingwood"]
  to   = vault_approle_auth_backend_role.legacy_workspace["kubernetes-tack-prod-collingwood"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["kubernetes-tack-prod-collingwood"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["kubernetes-tack-prod-collingwood"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["kubernetes-tack-prod-collingwood"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["kubernetes-tack-prod-collingwood"]
}

moved {
  from = vault_policy.workspace["kubernetes-tack-qa-suburban"]
  to   = vault_policy.legacy_workspace["kubernetes-tack-qa-suburban"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["kubernetes-tack-qa-suburban"]
  to   = vault_approle_auth_backend_role.legacy_workspace["kubernetes-tack-qa-suburban"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["kubernetes-tack-qa-suburban"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["kubernetes-tack-qa-suburban"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["kubernetes-tack-qa-suburban"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["kubernetes-tack-qa-suburban"]
}

moved {
  from = vault_policy.workspace["monitoring-service"]
  to   = vault_policy.legacy_workspace["monitoring-service"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["monitoring-service"]
  to   = vault_approle_auth_backend_role.legacy_workspace["monitoring-service"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["monitoring-service"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["monitoring-service"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["monitoring-service"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["monitoring-service"]
}

moved {
  from = vault_policy.workspace["p8z68"]
  to   = vault_policy.legacy_workspace["p8z68"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["p8z68"]
  to   = vault_approle_auth_backend_role.legacy_workspace["p8z68"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["p8z68"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["p8z68"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["p8z68"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["p8z68"]
}

moved {
  from = vault_policy.workspace["proxmox-access-p8z68"]
  to   = vault_policy.legacy_workspace["proxmox-access-p8z68"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["proxmox-access-p8z68"]
  to   = vault_approle_auth_backend_role.legacy_workspace["proxmox-access-p8z68"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["proxmox-access-p8z68"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["proxmox-access-p8z68"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["proxmox-access-p8z68"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["proxmox-access-p8z68"]
}

moved {
  from = vault_policy.workspace["proxmox-access-r640"]
  to   = vault_policy.legacy_workspace["proxmox-access-r640"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["proxmox-access-r640"]
  to   = vault_approle_auth_backend_role.legacy_workspace["proxmox-access-r640"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["proxmox-access-r640"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["proxmox-access-r640"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["proxmox-access-r640"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["proxmox-access-r640"]
}

moved {
  from = vault_policy.workspace["proxmox-access-xr11"]
  to   = vault_policy.legacy_workspace["proxmox-access-xr11"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["proxmox-access-xr11"]
  to   = vault_approle_auth_backend_role.legacy_workspace["proxmox-access-xr11"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["proxmox-access-xr11"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["proxmox-access-xr11"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["proxmox-access-xr11"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["proxmox-access-xr11"]
}

moved {
  from = vault_policy.workspace["r640"]
  to   = vault_policy.legacy_workspace["r640"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["r640"]
  to   = vault_approle_auth_backend_role.legacy_workspace["r640"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["r640"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["r640"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["r640"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["r640"]
}

moved {
  from = vault_policy.workspace["seaweedfs-collingwood"]
  to   = vault_policy.legacy_workspace["seaweedfs-collingwood"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["seaweedfs-collingwood"]
  to   = vault_approle_auth_backend_role.legacy_workspace["seaweedfs-collingwood"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["seaweedfs-collingwood"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["seaweedfs-collingwood"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["seaweedfs-collingwood"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["seaweedfs-collingwood"]
}

moved {
  from = vault_policy.workspace["seaweedfs-suburban"]
  to   = vault_policy.legacy_workspace["seaweedfs-suburban"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["seaweedfs-suburban"]
  to   = vault_approle_auth_backend_role.legacy_workspace["seaweedfs-suburban"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["seaweedfs-suburban"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["seaweedfs-suburban"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["seaweedfs-suburban"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["seaweedfs-suburban"]
}

moved {
  from = vault_policy.workspace["secrets-sso"]
  to   = vault_policy.legacy_workspace["secrets-sso"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["secrets-sso"]
  to   = vault_approle_auth_backend_role.legacy_workspace["secrets-sso"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["secrets-sso"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["secrets-sso"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["secrets-sso"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["secrets-sso"]
}

moved {
  from = vault_policy.workspace["shared-apt"]
  to   = vault_policy.legacy_workspace["shared-apt"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-apt"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-apt"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-apt"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-apt"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-apt"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-apt"]
}

moved {
  from = vault_policy.workspace["shared-cloudflare-dns"]
  to   = vault_policy.legacy_workspace["shared-cloudflare-dns"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-cloudflare-dns"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-cloudflare-dns"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-cloudflare-dns"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-cloudflare-dns"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-cloudflare-dns"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-cloudflare-dns"]
}

moved {
  from = vault_policy.workspace["shared-cloudflare-r2"]
  to   = vault_policy.legacy_workspace["shared-cloudflare-r2"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-cloudflare-r2"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-cloudflare-r2"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-cloudflare-r2"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-cloudflare-r2"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-cloudflare-r2"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-cloudflare-r2"]
}

moved {
  from = vault_policy.workspace["shared-cloudflare-tokens"]
  to   = vault_policy.legacy_workspace["shared-cloudflare-tokens"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-cloudflare-tokens"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-cloudflare-tokens"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-cloudflare-tokens"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-cloudflare-tokens"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-cloudflare-tokens"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-cloudflare-tokens"]
}

moved {
  from = vault_policy.workspace["shared-cloudflare-waf"]
  to   = vault_policy.legacy_workspace["shared-cloudflare-waf"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-cloudflare-waf"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-cloudflare-waf"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-cloudflare-waf"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-cloudflare-waf"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-cloudflare-waf"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-cloudflare-waf"]
}

moved {
  from = vault_policy.workspace["shared-cloudflare-waf-silver-flare"]
  to   = vault_policy.legacy_workspace["shared-cloudflare-waf-silver-flare"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-cloudflare-waf-silver-flare"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-cloudflare-waf-silver-flare"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-cloudflare-waf-silver-flare"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-cloudflare-waf-silver-flare"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-cloudflare-waf-silver-flare"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-cloudflare-waf-silver-flare"]
}

moved {
  from = vault_policy.workspace["shared-cloudflare-zero-trust"]
  to   = vault_policy.legacy_workspace["shared-cloudflare-zero-trust"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-cloudflare-zero-trust"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-cloudflare-zero-trust"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-cloudflare-zero-trust"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-cloudflare-zero-trust"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-cloudflare-zero-trust"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-cloudflare-zero-trust"]
}

moved {
  from = vault_policy.workspace["shared-google-workspace"]
  to   = vault_policy.legacy_workspace["shared-google-workspace"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-google-workspace"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-google-workspace"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-google-workspace"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-google-workspace"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-google-workspace"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-google-workspace"]
}

moved {
  from = vault_policy.workspace["shared-tailscale"]
  to   = vault_policy.legacy_workspace["shared-tailscale"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["shared-tailscale"]
  to   = vault_approle_auth_backend_role.legacy_workspace["shared-tailscale"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["shared-tailscale"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["shared-tailscale"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["shared-tailscale"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["shared-tailscale"]
}

moved {
  from = vault_policy.workspace["tack-prod"]
  to   = vault_policy.legacy_workspace["tack-prod"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["tack-prod"]
  to   = vault_approle_auth_backend_role.legacy_workspace["tack-prod"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["tack-prod"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["tack-prod"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["tack-prod"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["tack-prod"]
}

moved {
  from = vault_policy.workspace["tack-qa"]
  to   = vault_policy.legacy_workspace["tack-qa"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["tack-qa"]
  to   = vault_approle_auth_backend_role.legacy_workspace["tack-qa"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["tack-qa"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["tack-qa"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["tack-qa"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["tack-qa"]
}

moved {
  from = vault_policy.workspace["xr11"]
  to   = vault_policy.legacy_workspace["xr11"]
}

moved {
  from = vault_approle_auth_backend_role.workspace["xr11"]
  to   = vault_approle_auth_backend_role.legacy_workspace["xr11"]
}

moved {
  from = vault_approle_auth_backend_role_secret_id.workspace["xr11"]
  to   = vault_approle_auth_backend_role_secret_id.legacy_workspace["xr11"]
}

moved {
  from = vault_kv_secret_v2.workspace_approle["xr11"]
  to   = vault_kv_secret_v2.legacy_workspace_approle["xr11"]
}
